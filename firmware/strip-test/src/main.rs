//! Firmware de réception de la carte support (`FABRICATION.md` §11).
//!
//! Séquence autonome, sans Wi-Fi ni BLE, pour que le réalisateur valide seul la carte support
//! et le ruban. Le voyant embarqué (GPIO2) est vert sur secteur, orange sur piles, bleu tant que
//! le bouton (GPIO9) est enfoncé. Le ruban (GPIO3, 144 LED) déroule en boucle : éteint 2 s, les
//! 8 premières LED en rouge faible 3 s, un chenillard blanc sur toute la longueur, un arc-en-ciel
//! à 25 % pendant 5 s, puis une rampe de blanc de 10 % à 100 % par paliers de 3 s, plafonnée par
//! `power::limit` à 3 A sur secteur et 1 A sur piles.
//!
//! La source est lue sur GPIO5 : niveau haut = secteur présent (diviseur de la carte support).
//! Le rappel interne vers le bas fait lire « piles » quand la broche est en l'air, par exemple
//! carte seule sur USB : le voyant est alors orange, c'est attendu.

use anyhow::Result;
use esp_idf_svc::hal::{
    gpio::{Gpio5, Gpio9, Input, PinDriver, Pull},
    peripherals::Peripherals,
};
use light_core::{power, Effect, LightCommand, LightState, Renderer, RGB8};
use log::info;
use rgb_led::WS2812RMT;
use std::{
    thread,
    time::{Duration, Instant},
};

/// Nombre de LED pilotées : le ruban entier, même si le client le raccourcit ensuite.
const LED_COUNT: usize = 144;
/// Plafonds de courant par source, en mA (`FABRICATION.md` §2).
const MAINS_MILLIAMPS: u32 = 3_000;
const BATTERY_MILLIAMPS: u32 = 1_000;
/// Période de rendu : 20 ms, soit 50 images par seconde.
const FRAME: Duration = Duration::from_millis(20);

const BLACK: RGB8 = RGB8 { r: 0, g: 0, b: 0 };
const RED_DIM: RGB8 = RGB8 { r: 10, g: 0, b: 0 };
const CHASE_WHITE: RGB8 = RGB8 {
    r: 60,
    g: 60,
    b: 60,
};
const STATUS_GREEN: RGB8 = RGB8 { r: 0, g: 40, b: 0 };
const STATUS_ORANGE: RGB8 = RGB8 { r: 50, g: 18, b: 0 };
const STATUS_BLUE: RGB8 = RGB8 { r: 0, g: 0, b: 60 };

/// Durées des étapes, en ms.
const OFF_MS: u32 = 2_000;
const FIRST_EIGHT_MS: u32 = 3_000;
const CHASE_STEP_MS: u32 = 40;
const RAINBOW_MS: u32 = 5_000;
const RAMP_STEP_MS: u32 = 3_000;

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Source {
    Mains,
    Battery,
}

impl Source {
    fn budget_ma(self) -> u32 {
        match self {
            Source::Mains => MAINS_MILLIAMPS,
            Source::Battery => BATTERY_MILLIAMPS,
        }
    }
    fn name(self) -> &'static str {
        match self {
            Source::Mains => "secteur",
            Source::Battery => "piles",
        }
    }
}

/// Banc de test : les deux drivers WS2812, les deux entrées, la trame courante.
struct Bench<'d> {
    strip: WS2812RMT<'d>,
    status: WS2812RMT<'d>,
    button: PinDriver<'d, Gpio9, Input>,
    mains: PinDriver<'d, Gpio5, Input>,
    frame: Vec<RGB8>,
    renderer: Renderer,
    source: Source,
    last_status: Option<RGB8>,
    over_budget: bool,
}

impl Bench<'_> {
    fn read_source(&self) -> Source {
        if self.mains.is_high() {
            Source::Mains
        } else {
            Source::Battery
        }
    }

    /// Relit la source et le bouton, met le voyant à jour.
    fn poll(&mut self) -> Result<()> {
        let source = self.read_source();
        if source != self.source {
            info!(
                "source : {} (plafond {} mA)",
                source.name(),
                source.budget_ma()
            );
            self.source = source;
        }
        let color = if self.button.is_low() {
            STATUS_BLUE
        } else if source == Source::Mains {
            STATUS_GREEN
        } else {
            STATUS_ORANGE
        };
        if self.last_status != Some(color) {
            self.status.set_pixel(color)?;
            self.last_status = Some(color);
        }
        Ok(())
    }

    /// Joue une étape pendant `duration_ms` : `paint(t_ms, trame, renderer)` dessine la trame,
    /// qui est ensuite plafonnée en courant puis envoyée au ruban si elle a changé.
    fn play(
        &mut self,
        name: &str,
        duration_ms: u32,
        mut paint: impl FnMut(u32, &mut [RGB8], &Renderer),
    ) -> Result<()> {
        info!("étape : {name} ({duration_ms} ms)");
        let start = Instant::now();
        let mut last_tick = start;
        let mut last_sent: Option<Vec<RGB8>> = None;
        loop {
            let now = Instant::now();
            let t_ms = now.duration_since(start).as_millis() as u32;
            if t_ms >= duration_ms {
                return Ok(());
            }
            self.renderer
                .tick(now.duration_since(last_tick).as_millis() as u32);
            last_tick = now;
            self.poll()?;

            paint(t_ms, &mut self.frame, &self.renderer);
            let estimated = power::estimate_ma(&self.frame);
            let budget = self.source.budget_ma();
            let sent = power::limit(&mut self.frame, budget);
            if sent < estimated && !self.over_budget {
                info!("trame ramenée de {estimated} à {sent} mA (budget {budget} mA)");
            }
            self.over_budget = sent < estimated;

            if last_sent.as_deref() != Some(self.frame.as_slice()) {
                self.strip.set_pixels(&self.frame)?;
                last_sent = Some(self.frame.clone());
            }
            thread::sleep(FRAME);
        }
    }

    fn sequence(&mut self) -> Result<()> {
        self.play("ruban éteint", OFF_MS, |_, frame, _| frame.fill(BLACK))?;

        self.play(
            "8 premières LED en rouge faible",
            FIRST_EIGHT_MS,
            |_, frame, _| {
                frame.fill(BLACK);
                frame.iter_mut().take(8).for_each(|p| *p = RED_DIM);
            },
        )?;

        let chase_ms = CHASE_STEP_MS * LED_COUNT as u32;
        self.play("chenillard blanc", chase_ms, |t, frame, _| {
            frame.fill(BLACK);
            let i = (t / CHASE_STEP_MS) as usize;
            if let Some(p) = frame.get_mut(i) {
                *p = CHASE_WHITE;
            }
        })?;

        let mut rainbow = LightState::default();
        rainbow.apply(LightCommand::SetEffect(Effect::Rainbow));
        rainbow.apply(LightCommand::SetBrightness(64)); // 25 %
        self.play("arc-en-ciel à 25 %", RAINBOW_MS, |_, frame, renderer| {
            renderer.render(&rainbow, frame)
        })?;

        for step in 1..=10u32 {
            let level = (255 * step / 10) as u8;
            let white = RGB8::new(level, level, level);
            let name = format!(
                "blanc {} % (demandé {} mA)",
                step * 10,
                power::estimate_ma(&vec![white; LED_COUNT])
            );
            self.play(&name, RAMP_STEP_MS, |_, frame, _| frame.fill(white))?;
        }
        Ok(())
    }
}

fn main() -> Result<()> {
    esp_idf_svc::sys::link_patches();
    esp_idf_svc::log::EspLogger::initialize_default();

    let peripherals = Peripherals::take()?;
    let status = WS2812RMT::new(peripherals.pins.gpio2, peripherals.rmt.channel0)?;
    let strip = WS2812RMT::new(peripherals.pins.gpio3, peripherals.rmt.channel1)?;
    let mut button = PinDriver::input(peripherals.pins.gpio9)?;
    button.set_pull(Pull::Up)?;
    let mut mains = PinDriver::input(peripherals.pins.gpio5)?;
    mains.set_pull(Pull::Down)?;

    let mut bench = Bench {
        strip,
        status,
        button,
        mains,
        frame: vec![BLACK; LED_COUNT],
        renderer: Renderer::default(),
        source: Source::Battery,
        last_status: None,
        over_budget: false,
    };
    bench.source = bench.read_source();
    info!(
        "firmware de réception : {LED_COUNT} LED sur GPIO3, voyant GPIO2, bouton GPIO9, \
         secteur sur GPIO5 ; source : {} (plafond {} mA)",
        bench.source.name(),
        bench.source.budget_ma()
    );

    loop {
        bench.sequence()?;
    }
}
