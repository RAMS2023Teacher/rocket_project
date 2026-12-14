// Builds docs/Rocket_Build_Guide.docx (student handout for the C6 Lite rocket).
// Run: SKILL_DIR=<perkins-cs-docs skill folder> node tools/make_handout.js
const { Document, Packer, Paragraph, TextRun, ImageRun, AlignmentType, BorderStyle, Table, TableRow, TableCell, WidthType, VerticalAlign, ShadingType, Footer, PageNumber } = require("docx");
const fs = require("fs"), path = require("path");
const { tokenizeLine, styleFor } = require(process.env.SKILL_DIR + "/scripts/codecolor.js");
const ROOT = path.join(__dirname, "..");

const PAGE_W = 12240, PAGE_H = 15840, MARGIN = 800, CW = PAGE_W - 2 * MARGIN;
const COLOR = "1B5E42", LIGHT = "EAF3EE", BLACK = "1A1A1A", GRAY = "5B6770", CODEBG = "F1F4F7", AMBER = "FFF3CD", AMBERB = "B26A00";
const none = { style: BorderStyle.NONE, size: 0, color: "FFFFFF" };
const noB = () => ({ top: none, bottom: none, left: none, right: none, insideHorizontal: none, insideVertical: none });
const gridB = (c = "B8C2D0", s = 4) => { const b = { style: BorderStyle.SINGLE, size: s, color: c }; return { top: b, bottom: b, left: b, right: b, insideHorizontal: b, insideVertical: b }; };
const tr = (t, o = {}) => new TextRun({ text: t, color: o.color || BLACK, size: o.size || 21, bold: !!o.bold, italics: !!o.italics, font: o.font });
const runs = (p) => (typeof p === "string" ? [p] : p).map((x) => (typeof x === "string" ? tr(x) : tr(x[0], x[1] || {})));
const para = (p, after = 80, extra = {}) => new Paragraph({ spacing: { after }, children: runs(p), ...extra });
const heading = (t, o = {}) => new Paragraph({ pageBreakBefore: !!o.pageBreak, spacing: { before: o.before === undefined ? 180 : o.before, after: 80 }, keepNext: true,
  border: { bottom: { style: BorderStyle.SINGLE, size: 4, color: COLOR } }, children: [new TextRun({ text: t, bold: true, color: COLOR, size: 26 })] });
const sub = (t) => new Paragraph({ spacing: { before: 90, after: 40 }, keepNext: true, children: [new TextRun({ text: t, bold: true, color: COLOR, size: 22 })] });
const bullet = (p, after = 40) => new Paragraph({ spacing: { after }, indent: { left: 260, hanging: 220 }, children: [tr("•  ", { bold: true, color: COLOR }), ...runs(p)] });
const check = (p, after = 55) => new Paragraph({ spacing: { after }, indent: { left: 340, hanging: 340 }, tabStops: [{ type: "left", position: 340 }], keepLines: true,
  children: [new TextRun({ text: "☐\t", bold: true, color: COLOR, size: 24 }), ...runs(p)] });
const c = (t) => [t, { font: "Consolas", size: 19, bold: true, color: "0B6EA8" }];
const b = (t) => [t, { bold: true }];
const gap = (after = 60) => new Paragraph({ spacing: { after }, children: [] });
const lines = (n, w = 88) => Array.from({ length: n }, () => new Paragraph({ spacing: { after: 110 }, children: [tr("_".repeat(w), { color: "999999" })] }));
const img = (file, w, h, after = 60) => new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after }, children: [new ImageRun({ data: fs.readFileSync(path.join(ROOT, file)), transformation: { width: w, height: h }, type: "png" })] });

function callout(title, parts, fill = LIGHT, border = COLOR, w = CW) {
  const bd = { style: BorderStyle.SINGLE, size: 8, color: border };
  return new Table({ width: { size: w, type: WidthType.DXA }, columnWidths: [w], borders: { top: bd, bottom: bd, left: bd, right: bd, insideHorizontal: none, insideVertical: none },
    rows: [new TableRow({ cantSplit: true, children: [new TableCell({ width: { size: w, type: WidthType.DXA }, shading: { fill }, margins: { top: 90, bottom: 90, left: 180, right: 180 }, children: [
      ...(title ? [new Paragraph({ spacing: { after: 40 }, children: [new TextRun({ text: title, bold: true, color: border, size: 22 })] })] : []), ...parts] })] })] });
}
function table(cols, head, rows, o = {}) {
  const total = cols.reduce((a, x) => a + x, 0);
  const cell = (v, i, isHead) => {
    const base = { width: { size: cols[i], type: WidthType.DXA }, margins: { top: o.padY || 50, bottom: o.padY || 50, left: 100, right: 90 }, verticalAlign: VerticalAlign.CENTER };
    if (isHead) return new TableCell({ ...base, shading: { fill: COLOR }, children: [new Paragraph({ spacing: { after: 0 }, children: [tr(v, { bold: true, color: "FFFFFF", size: 20 })] })] });
    return new TableCell({ ...base, shading: o.shadeFirst && i === 0 ? { fill: LIGHT } : undefined, children: [new Paragraph({ spacing: { after: 0 }, children: runs(v) })] });
  };
  return new Table({ width: { size: total, type: WidthType.DXA }, columnWidths: cols, borders: gridB(), rows: [
    ...(head ? [new TableRow({ tableHeader: true, cantSplit: true, children: head.map((h, i) => cell(h, i, true)) })] : []),
    ...rows.map((r) => new TableRow({ cantSplit: true, height: o.rowH ? { value: o.rowH, rule: "atLeast" } : undefined, children: r.map((v, i) => cell(v, i, false)) }))] });
}
function twoCol(left, right, lw, gapW = 300) {
  const rw = CW - lw - gapW;
  const tc = (w, ch) => new TableCell({ width: { size: w, type: WidthType.DXA }, verticalAlign: VerticalAlign.TOP, margins: { top: 0, bottom: 0, left: 0, right: 0 }, children: ch });
  return new Table({ width: { size: CW, type: WidthType.DXA }, columnWidths: [lw, gapW, rw], borders: noB(), rows: [new TableRow({ children: [tc(lw, left), tc(gapW, [new Paragraph({ children: [] })]), tc(rw, right)] })] });
}

// ---- CircuitPython colouring on top of the MakeCode highlighter ----
const KW = new Set(["try", "except", "not", "and", "or", "None", "as", "break", "Exception"]);
const OBJ = new Set(["cp", "board", "time", "math", "servo", "pwmio", "latch", "baro", "adafruit_bmp280"]);
function codeRuns(line, size) {
  const toks = tokenizeLine(line);
  toks.forEach((t, j) => {
    const next = toks.slice(j + 1).find((x) => x.k !== "ws");
    if (KW.has(t.t)) t.k = "keyword";
    else if (OBJ.has(t.t) && (t.k === "variable" || t.k === "func") && (!next || next.t !== "(")) t.k = "ns";
  });
  return (toks.length ? toks : [{ t: " ", k: "ws" }]).map((t) => {
    const st = styleFor(t.k);
    return new TextRun({ text: t.t, font: "Consolas", size, color: st.color, bold: !!st.bold, italics: !!st.italic, shading: st.hl ? { type: ShadingType.CLEAR, color: "auto", fill: st.hl } : undefined });
  });
}
const codeBlock = (ls, size = 16) => ls.map((l) => new Paragraph({ spacing: { after: 0, line: 228 }, indent: { left: 80, right: 60 }, shading: { type: ShadingType.CLEAR, color: "auto", fill: CODEBG }, children: codeRuns(l, size) }));

const kids = [];
const push = (...x) => kids.push(...x);

// ================= PAGE 1 =================
const logo = fs.readFileSync(process.env.SKILL_DIR + "/assets/cs_logo_green.png");
push(new Table({ width: { size: CW, type: WidthType.DXA }, columnWidths: [CW - 1500, 1500], borders: noB(), rows: [new TableRow({ children: [
  new TableCell({ width: { size: CW - 1500, type: WidthType.DXA }, verticalAlign: VerticalAlign.CENTER, margins: { top: 0, bottom: 0, left: 0, right: 200 }, children: [
    new Paragraph({ spacing: { after: 30 }, children: [new TextRun({ text: "Servo-Deploy Rocket: Build Guide", bold: true, size: 38, color: COLOR })] }),
    new Paragraph({ spacing: { after: 0 }, children: [new TextRun({ text: "Computer Science · Circuit Playground Express + CircuitPython · C6-5 motor", italics: true, size: 21, color: BLACK })] })] }),
  new TableCell({ width: { size: 1500, type: WidthType.DXA }, verticalAlign: VerticalAlign.CENTER, margins: { top: 0, bottom: 0, left: 200, right: 40 },
    children: [new Paragraph({ alignment: AlignmentType.RIGHT, children: [new ImageRun({ data: logo, transformation: { width: 70, height: 69 }, type: "png" })] })] })] })] }));
push(new Paragraph({ spacing: { before: 70, after: 100 }, border: { bottom: { style: BorderStyle.SINGLE, size: 8, color: COLOR } }, children: [] }));
push(para([["Name: ______________________________      Date: ________________", { color: GRAY }]], 100));

push(callout("🚀 Your Mission", [
  para("Build a 3D-printed rocket that opens its own nose cone and releases a parachute. A tiny computer inside the rocket feels the launch, counts the seconds, and turns a motor called a servo to open the nose at the top of the flight.", 0)]));
push(gap(60));

push(twoCol([
  heading("How It Works", { before: 60 }),
  para("Every computer system has three jobs. Your rocket does all three:", 60),
  bullet([b("Input: "), "the board's motion sensor (an accelerometer) feels the push of lift-off."]),
  bullet([b("Process: "), "your code starts a timer and decides when the rocket is at its highest point (the apogee)."]),
  bullet([b("Output: "), "the servo turns the latch disc 90°. Rubber bands pull the two nose shells open and the parachute comes out."]),
  gap(40),
  callout("⚠ Safety Rules", [
    bullet("Only Mr. Perkins handles rocket motors and igniters.", 30),
    bullet("The battery is a LiPo. Never bend, poke or squeeze it. If it looks puffy, stop and tell Mr. Perkins.", 30),
    bullet("Keep the switch on SAFE any time you are holding the rocket.", 30),
    bullet("Wear safety glasses when you test the nose.", 0),
  ], AMBER, AMBERB, 5000),
], [img("docs/parts_labeled.png", 345, 283, 20),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 0 }, children: [tr("The rocket cut in half so you can see inside.", { italics: true, color: GRAY, size: 18 })] })], 5000, 240));

push(heading("Parts Checklist"));
push(twoCol([
  sub("3D-printed parts"),
  check([c("fin_can"), " (1) and ", c("fin"), " (3)"]),
  check([c("tray"), " (1) and ", c("bay_tube"), " (1)"]),
  check([c("crown"), " (1) and ", c("keeper"), " (1)"]),
  check([c("nose_shell"), " (2)"]),
  check([c("motor_cap"), " (1)"]),
  sub("Tools"),
  check("Small Phillips screwdriver, scissors, pencil"),
  check("Super glue (ask before you use it)"),
  check("Soldering iron (with an adult)"),
], [
  sub("Electronics and hardware"),
  check("Circuit Playground Express and USB cable"),
  check("SG90 micro servo with its horns and screws"),
  check("3.7 V LiPo battery, 150 mAh, with JST plug"),
  check("7 short M3 screws (8 mm) and 2 longer M3 screws (10 mm)"),
  check("2 small rubber bands"),
  check("2 pieces of 3D-printer filament, 20 mm long (hinge pins)"),
  check("Parachute (15 inch) and 60 cm of cord"),
  check("Double-sided foam tape and aluminum tape"),
], 4700, 300));

// ================= PAGE 2: WIRING + BUILD =================
push(heading("Step 1: Wire It Up", { pageBreak: true, before: 0 }));
push(para("The servo has three wires. Each one goes to a gold pad on the board. Read the labels printed on your board to find the right pads.", 60));
push(img("docs/wiring_handout.png", 475, 260, 60));
push(twoCol([
  table([1900, 1350, 1750], ["Servo wire", "Board pad", "Job"], [
    [[["orange", { bold: true, color: "C2410C" }], " or yellow"], [c("A1")], "signal"],
    [[["red", { bold: true, color: "C62828" }]], [c("VOUT")], "power"],
    [[["brown", { bold: true, color: "6B4423" }], " or black"], [c("GND")], "ground"],
  ]),
], [
  bullet(["Use ", c("VOUT"), ", not ", c("3.3V"), ". VOUT gives the servo power straight from the battery."], 40),
  bullet("The dashed part of the picture is an optional height sensor. Skip it unless you were given one.", 40),
  bullet("Solder the wires to the pads with an adult, or bolt them on with small screws and nuts.", 0),
], 5000, 300));
push(gap(40));
push(callout("⚠ Before you plug in the battery", [para(["Look at the ", b("+"), " mark next to the battery plug on the board. The ", b("red"), " battery wire must be on that side. If it is not, stop. A backwards battery can ruin the board."], 0)], AMBER, AMBERB));

push(heading("Step 2: Build the Rocket"));
push(para([["Work in order. Check each box when the step is done.", { italics: true, color: GRAY }]], 60));
[
  [b("Fins. "), "Glue the three fins into the slots on the fin can. Look from the tail to make sure they are straight. Let the glue dry."],
  [b("Foil. "), "Stick aluminum tape on the bottom of the tray. This protects it from the motor's hot gas."],
  [b("Battery and board. "), "Foam-tape the battery to the tray floor. Put foam tape on the four pads and press the board on top. The battery plug points at the notch in the tray's rim."],
  [b("Servo. "), "Drop the servo into the crown from the top. The shaft goes in the center. Screw it down with the two screws that came with the servo."],
  [b("Cord. "), "Tie the parachute cord around the thin bar of the crown. Tie the other end to the parachute."],
  [b("Wire. "), "Connect the three servo wires (Step 1). Plug in the battery. The lights should turn on."],
  [b("Bay tube. "), "Slide the bay tube down over the tray. The bump on the side fits over the battery plug. Put in the two bottom M3 screws, but leave the heads sticking out 1 mm. The rubber bands hook here later."],
  [b("Crown. "), "Screw the crown onto the top of the bay tube with three M3 screws."],
  [b("Fin can. "), "Push the tray into the fin can and add two M3 screws."],
  [b("Latch. "), "Slide the switch to SAFE so the servo moves to its closed spot. Set the keeper disc on the servo, drop the two-arm horn into its groove, and add the horn screw. The two notches must point sideways, away from the hinges."],
  [b("Nose. "), "Pin each nose shell to the crown with a piece of filament. Loop a rubber band over the two pegs on each shell and under the screw head below it."],
].forEach((s, i) => push(check([[`${i + 1}.  `, { bold: true, color: COLOR }], ...s])));

const LIGHTS = table([2500, 2500, CW - 5000], ["Lights", "Sound", "What it means"], [
  [[["Blue", { bold: true, color: "1D4ED8" }]], "none", "SAFE. Button A works the latch."],
  [[["Red", { bold: true, color: "C62828" }]], "short beep every 3 s", "ARMED. Waiting for lift-off. Hands off!"],
  [[["Yellow", { bold: true, color: "A16207" }]], "none", "Flying. The timer is running."],
  [[["Green", { bold: true, color: "15803D" }]], "long beeps", "Nose is open. The beeps help you find the rocket."],
], { padY: 35 });
// ================= PAGE 3: CODE =================
push(heading("Step 3: Load the Code", { pageBreak: true, before: 0 }));
push(check(["Plug the board into the computer. A drive named ", c("CIRCUITPY"), " shows up. (If you see ", c("CPLAYBOOT"), " instead, ask Mr. Perkins to install CircuitPython.)"]));
push(check(["Copy the ", c("adafruit_motor"), " folder into the ", c("lib"), " folder on the drive. This library knows how to talk to servos."]));
push(check(["Open ", c("code.py"), " on the drive, replace everything with the code below, and save. The board restarts and runs it."]));
const src = fs.readFileSync(path.join(ROOT, "firmware_c6/code.py"), "utf8").replace(/\s+$/, "").split("\n");
const start = src.findIndex((l) => l.startsWith("import time"));
const body = src.slice(start).filter((l, i, a) => !(l === "" && a[i - 1] === ""));
const cut = body.findIndex((l) => l.startsWith("def fly"));
push(sub("code.py, part 1 of 2: set-up and SAFE mode"));
push(...codeBlock(body.slice(0, cut - 1), 15));
push(new Paragraph({ pageBreakBefore: true, spacing: { before: 0, after: 40 }, keepNext: true, children: [new TextRun({ text: "code.py, part 2 of 2: ARMED mode and the flight", bold: true, color: COLOR, size: 22 })] }));
push(...codeBlock(body.slice(cut), 15));

push(heading("How the Code Works"));
push(table([2500, CW - 2500], ["Part of the code", "What it does"], [
  [[c("import ...")], "Loads the tools the program needs: time, math, the servo library, and the board's sensors."],
  [[c("LATCH_CLOSED"), " / ", c("LATCH_OPEN")], "Settings. The two servo angles. Change these if your latch does not line up."],
  [[c("DEPLOY_SECONDS")], "Setting. How long after lift-off the nose opens."],
  [[c("g_force()")], [["A function that reads the motion sensor and returns how hard the rocket is being pushed. Sitting still is 1 g.", {}]]],
  [[c("safe_mode()")], "Runs while the switch is on SAFE. Blue lights. Button A opens and closes the latch so you can pack the parachute."],
  [[c("fly()")], [["Runs when the switch is on ARMED. It has three parts: ", {}], b("wait"), [" for a push bigger than 2.5 g, ", {}], b("count"), [" the seconds, then ", {}], b("deploy"), [" by turning the servo.", {}]]],
  [[c("while True:")], "The main loop. It runs safe_mode, then fly, forever."],
], { shadeFirst: true, padY: 40 }));
push(heading("What the Lights and Sounds Mean", { pageBreak: true, before: 0 }));
push(LIGHTS);
push(heading("Step 4: Test on the Ground"));
push(check(["Switch on SAFE. Press ", b("Button A"), " with a pencil through the opening in the crown. The latch disc turns and both nose shells pop open."]));
push(check("Fold the parachute loosely and set it in the nose. Close the shells and press Button A to lock them."));
push(check(["Slide the switch to ARMED (red lights). Hold the rocket and give it one quick, hard shake ", b("upward"), ". The lights turn yellow, and about 5 seconds later the nose opens."]));
push(check("Do this 10 times in a row. If it fails even once, find out why before you fly."));

push(heading("Step 5: Launch Day"));
push(twoCol([
  check("Battery charged and plugged in"),
  check("Parachute packed, nose locked"),
  check("Mr. Perkins loads the motor and screws on the motor cap"),
  check("Rocket slides freely on the launch rod"),
], [
  check("Switch to ARMED last. Listen for the beep."),
  check("Everyone back at least 15 feet (5 m)"),
  check("Countdown and launch!"),
  check("After landing: switch to SAFE first, then pick it up"),
], 5100, 300));

push(heading("Think About It"));
push(para([b("1. "), "Why does the code wait for 5 high readings in a row before it decides the rocket has launched?"], 60));
push(...lines(2));
push(para([b("2. "), "Your nose opened while the rocket was still going up. Which setting would you change, and would you make it bigger or smaller?"], 60));
push(...lines(2));
push(heading("Flight Log"));
push(table([900, 1500, 1700, 2200, CW - 6300], ["Flight", "Date", "Wind", "Did the nose open?", "What happened / what to change"],
  [["1", "", "", "", ""], ["2", "", "", "", ""], ["3", "", "", "", ""]], { rowH: 520 }));
push(gap(80));
push(para([["❗ Reminder: ", { bold: true, color: "C62828" }], ["When you're finished, turn this sheet in to the turn-in bin.", { bold: true }]], 0));

const doc = new Document({
  styles: { default: { document: { run: { size: 21 } } } },
  sections: [{ properties: { page: { size: { width: PAGE_W, height: PAGE_H }, margin: { top: 720, bottom: 720, left: MARGIN, right: MARGIN } } },
    footers: { default: new Footer({ children: [new Paragraph({ alignment: AlignmentType.CENTER, children: [new TextRun({ text: "Servo-Deploy Rocket Build Guide · page ", size: 16, color: GRAY }), new TextRun({ children: [PageNumber.CURRENT], size: 16, color: GRAY })] })] }) },
    children: kids }],
});
Packer.toBuffer(doc).then((buf) => { fs.writeFileSync(path.join(ROOT, "docs/Rocket_Build_Guide.docx"), buf); console.log("ok"); });
