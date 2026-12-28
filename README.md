# FPGA at hand

[Русская версия](README.ru.md)

A handbook for my students who take their first steps in FPGA: the Verilog language and the Sipeed Tang Nano 20K board.

**[Open the handbook](https://fpga-helper.vercel.app)** (in Russian)

![A page of the handbook: a logic gate simulator with two switches, an AND gate, a lamp and a truth table](.github/images/gates.png)

*The logic gate simulator. The student flips the switches, the lamp lights up, and the truth table fills in. Below the gate is the same circuit as one line of Verilog.*

## Why I made it

I teach electronics and Arduino programming to children. Some of them grow up and want to go further. For them I am preparing a next stage: FPGA, a chip in which you do not write a program but build your own circuit.

After Arduino, this is a big step. A program does one thing after another; in an FPGA, everything works at the same time. Many habits from Arduino lead to mistakes here. I wanted one place where a student can quickly find the answer during a lesson or at home, in simple words and in their own language.

## What is inside

- **Things to try in the browser:** a logic gate simulator, a LUT builder, a board pin map, calculators
- **From Arduino to Verilog:** what is similar, and where the comparison misleads
- **Ready building blocks:** a counter, a button, a state machine, PWM, UART, sound, HDMI, memory
- **Errors in plain language:** the message, its cause, and how to fix it
- **First steps** on macOS and Windows, a course map, and a cheat sheet to print

The Verilog building blocks are checked by simulation and synthesis, so a student can trust the code they copy.

## More teaching tools

- [FPGA SIM](https://github.com/Rekotek/fpga-sim): FPGA boards simulated in the browser
- [ESP32 at hand](https://github.com/Rekotek/esp32-helper): the same kind of handbook for the ESP32-S3 course
- [Circuit editor](https://github.com/Rekotek/circuit-editor): large, clear circuit cards for children to read, print and draw
- [LED Matrix 8×8 Editor](https://github.com/Rekotek/led-matrix-editor): draw a picture, get the code for an Arduino LED matrix

## For developers

The site is made with [VitePress](https://vitepress.dev).

```
npm install
npm run docs:dev
```

The structure of the project and the checks are described in [`README.ru.md`](README.ru.md) (in Russian).

## License

MIT, see [`LICENSE`](LICENSE).
