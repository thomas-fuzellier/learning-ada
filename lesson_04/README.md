# Lesson 04 — Control structures

**Phase 1 — Fundamentals**

Make a program choose and repeat: `if` / `elsif` / `else`, exhaustive `case` statements,
the three loop forms (`loop`, `while`, `for`), `exit when` and named loops.
The compiler refuses non-Boolean conditions, ambiguous `and` / `or` mixes and `case`
statements that forget a value; the remaining errors show up as `Constraint_Error`.

Course notes (French): [`lecon_04_structures_de_controle.pdf`](lecon_04_structures_de_controle.pdf)

## Objectives

- Write conditions with `if` / `elsif` / `else` and with `if` expressions.
- Choose between `and` / `or` and the short-circuit forms `and then` / `or else`.
- Write exhaustive `case` statements and expressions, and avoid `when others` on enumerations.
- Use the three loop forms, including `reverse` and loops over an enumeration.
- Leave a loop with `exit when`, and several nested loops with a named loop.
- Declare per-iteration constants in a `declare` block, and test a range with `in`.
- Predict whether an out-of-range value is reported at compile time or raised at run time
  when loops are involved.

## Key points

### `if` / `elsif` / `else`

```ada
if Altitude < Terrain_Limit then
   Put_Line ("TERRAIN WARNING");
elsif Altitude < Low_Limit then
   Put_Line ("LOW ALTITUDE");
else
   Put_Line ("CRUISE");
end if;
```

| | C | Python | Ada |
|---|---|---|---|
| Syntax | `if (c) { } else if (c) { }` | `if c: … elif c: …` | `if c then … elsif c then … end if;` |
| Condition | Any integer | Anything (truthiness) | **`Boolean` only** |

`if Count then` does not compile when `Count` is an `Integer`: write `if Count /= 0 then`.

### Combining conditions

| Operator | Evaluates the right operand | C equivalent |
|---|---|---|
| `A and B` | Always | `a & b` |
| `A and then B` | Only if `A` is true | `a && b` |
| `A or B` | Always | `a \| b` |
| `A or else B` | Only if `A` is false | `a \|\| b` |

```ada
if Divisor /= 0 and then Total / Divisor > 10 then
```

With a plain `and`, the division is evaluated even when `Divisor = 0` and raises
`Constraint_Error`. Mixing `and` and `or` without parentheses is a compilation error:
`(Armed and Locked) or Override` and `Armed and (Locked or Override)` mean different things,
and Ada makes you choose.

An `if` expression produces a value (Ada 2012). Parentheses and `else` are mandatory:

```ada
Gear : constant String :=
  (if Altitude < Gear_Down_Limit then "DOWN" else "UP");
```

### `case`

```ada
case Status is
   when Tentative =>
      Put_Line ("waiting for confirmation");
   when Confirmed | Coasting =>
      Put_Line ("tracking");
   when Lost =>
      Put_Line ("dropped");
end case;
```

- **Exhaustive**: every value of the subtype must be covered, or compilation fails.
- **No duplicates**: a value may appear only once.
- **Static choices**: no variable in a `when`; use `if` instead.
- **Discrete types only**: integers, enumerations, `Character`, modular types.
- No fall-through and no `break`, unlike C.

Adding `Jammed` to the enumeration without updating the `case` statements gives:

```
ex02_track_report.adb:12:14: error: missing case value: "Jammed"
ex02_track_report.adb:18:10: error: missing case value: "Jammed"
```

Avoid `when others` on an enumeration: a new value would silently fall into the default
branch, and the compiler would no longer list the code to update.
`when others` is required on `Integer` or `Character`, unless the selector belongs to a
subtype with static bounds, such as a `for` loop parameter over `1 .. Turn_Count`.

A `case` expression separates its alternatives with commas:

```ada
Code : constant String :=
  (case Status is
     when Tentative            => "TNT",
     when Confirmed | Coasting => "TRK",
     when Lost                 => "LST");
```

### Loops

```ada
loop                                  --  infinite
   Process_Next_Plot;
end loop;

while Fuel > 0 loop
   Fuel := Fuel - 1;
end loop;

for I in reverse 1 .. 5 loop          --  5, 4, 3, 2, 1
   Put_Line (I'Image);
end loop;

for S in Track_Status loop            --  every value of the enumeration
   Put_Line (S'Image);
end loop;
```

| | C | Python | Ada |
|---|---|---|---|
| Range | `for (i = 1; i <= 5; i++)` | `range(1, 6)` | `1 .. 5`, both bounds included |
| Reverse | `i--` | `range(5, 0, -1)` | `reverse 1 .. 5` |
| Step | `i += 2` | `range(0, 10, 2)` | None: compute `2 * I` |
| Skip an iteration | `continue` | `continue` | None: wrap the body in an `if` |

- The loop parameter is not declared, is **constant** inside the body, and does not exist after the loop.
- `for I in 5 .. 1 loop` runs **zero** times, without any error: the range is empty.

### Leaving a loop

`exit when Condition;` is the idiomatic form and may appear anywhere in the body.
Ada has no `do … while`: put `exit when` at the end of a `loop`.
Keep `if … exit; end if;` for the case where something must be done before leaving.

A named loop leaves several nested loops at once; the name is repeated after `end loop`:

```ada
Engagement : for Target in 1 .. Target_Count loop
   while Shot < Missiles_Needed loop
      if Remaining_Missiles = 0 then
         Put_Line ("MAGAZINE EMPTY, ENGAGEMENT STOPPED");
         exit Engagement;
      end if;
      ...
   end loop;
end loop Engagement;
```

Prefer `<` to `/=` in loop conditions: if a bug overshoots the target, `<` still stops.

### `declare` blocks and membership tests

A `declare` block holds constants that are recomputed at each iteration:

```ada
for Step in 0 .. Last_Step loop
   declare
      Altitude : constant Altitude_M := Altitude_M (Step) * Step_M;
   begin
      Put_Line ("Alt" & Altitude'Image);
   end;
end loop;
```

A membership test checks a value against a subtype or a range:

```ada
subtype Forbidden_Sector is Heading_Deg range 180 .. 269;

if Heading in Forbidden_Sector then ...
if Altitude not in 0 .. 1_000 then ...
if Status in Coasting | Lost then ...
```

### Compile time or run time?

| Situation | Build | Run |
|---|---|---|
| Static constant out of range (`Loaded_Missiles := 9`) | Warning, turned into a failure by `compile_checks = "Errors"` | No executable |
| Value computed in a loop (`Last_Step = 9`) | Silent | `Constraint_Error` |
| Loop range wider than the `case` choices | `missing case value: 6` | — |

GNAT tracks static values and straight-line code, but generally not values computed
across loop iterations. Inside loops, check before acting so that `Constraint_Error`
can never be raised.

## Exercises

Each exercise is a separate main program declared in `lesson_04.gpr`.
Run one with `bin/<name>.exe` (Windows) or `bin/<name>` (Linux).

| # | File | Topic |
|---|---|---|
| 1 | [`src/ex01_altitude_alert.adb`](src/ex01_altitude_alert.adb) | `for`, `if` / `elsif`, `if` expression, `declare` |
| 2 | [`src/ex02_track_report.adb`](src/ex02_track_report.adb) | Exhaustive `case` statement and expression |
| 3 | [`src/ex03_heading_turns.adb`](src/ex03_heading_turns.adb) | `case` on a loop parameter, membership test, `exit` |
| 4 | [`src/ex04_salvo_control.adb`](src/ex04_salvo_control.adb) | `while`, named loop, no `Constraint_Error` |

### Exercise 1 — Altitude alert

Declare `Altitude_M` from 0 to 2 000 m. A `for Step in 0 .. Last_Step` loop (`Last_Step = 6`)
computes an altitude of `Step * 250` m in a `declare` block. An `if` / `elsif` / `else`
**statement** prints the zone (`TERRAIN` below 300 m, `LOW` below 1 000 m, `CRUISE` below
1 500 m, `HIGH` above); an `if` **expression** gives the landing gear (`DOWN` below 500 m).

```
ALTITUDE ALERT
Alt 0 m: TERRAIN, gear DOWN
Alt 250 m: TERRAIN, gear DOWN
Alt 500 m: LOW, gear UP
Alt 750 m: LOW, gear UP
Alt 1000 m: CRUISE, gear UP
Alt 1250 m: CRUISE, gear UP
Alt 1500 m: HIGH, gear UP
```

Then predict and check what happens with `Last_Step = 9`.

### Exercise 2 — Track report

Loop over `Track_Status`. A `case` **expression** gives a short code (`TNT`, `TRK` for both
`Confirmed` and `Coasting`, `LST`); a `case` **statement** prints the details.
`when others` is not allowed.

```
TRACK REPORT
TENTATIVE [TNT]: waiting for confirmation
CONFIRMED [TRK]: tracking
COASTING [TRK]: tracking, no recent plot
LOST [LST]: dropped
```

Then add `Jammed` to the type, read the build errors and remove it.

### Exercise 3 — Heading turns and forbidden sector

A modular heading starts at 10° and receives up to five turns: -30, 400, -725, 190 and 45,
each given by a `case` expression on the turn number. If the heading enters the subtype
`Forbidden_Sector` (180 to 269), tested with `in`, the program prints an alert and applies
no further turn. No `when others`, no `goto`.

```
HEADING TURNS
Start: 10
Turn 1:-30 -> 340
Turn 2: 400 -> 20
Turn 3:-725 -> 15
Turn 4: 190 -> 205
FORBIDDEN SECTOR, TURNS ABORTED
Final heading: 205
```

Then predict and check what happens when the loop runs six turns without changing the `case`.

### Exercise 4 — Salvo control

A launcher loaded with 8 missiles (`Missile_Count is range 0 .. 8`) engages three targets
needing 2, 3 and 4 missiles. When the magazine is empty at the time of a shot, the whole
engagement stops with a named loop and `exit`. The program must never raise
`Constraint_Error`; no `goto`, no Boolean flag.

```
SALVO CONTROL
Loaded: 8
Target 1: shot 1, remaining 7
Target 1: shot 2, remaining 6
Target 2: shot 1, remaining 5
Target 2: shot 2, remaining 4
Target 2: shot 3, remaining 3
Target 3: shot 1, remaining 2
Target 3: shot 2, remaining 1
Target 3: shot 3, remaining 0
MAGAZINE EMPTY, ENGAGEMENT STOPPED
Targets fully engaged: 2
```

Then predict and check what happens with 9 loaded missiles.

## Solutions

Try each exercise before reading this section.

<details>
<summary>Exercise 1 — Altitude alert</summary>

```ada
--  Classifies a sequence of altitudes with if/elsif and an if expression
with Ada.Text_IO;
use Ada.Text_IO;

procedure Ex01_Altitude_Alert is
   type Altitude_M is range 0 .. 2_000;

   Step_M          : constant Altitude_M := 250;
   Terrain_Limit   : constant Altitude_M := 300;
   Low_Limit       : constant Altitude_M := 1_000;
   Cruise_Limit    : constant Altitude_M := 1_500;
   Gear_Down_Limit : constant Altitude_M := 500;

   Last_Step : constant Natural := 6;
begin
   Put_Line ("ALTITUDE ALERT");

   for Step in 0 .. Last_Step loop
      declare
         Altitude : constant Altitude_M := Altitude_M (Step) * Step_M;

         Gear : constant String :=
           (if Altitude < Gear_Down_Limit then "DOWN" else "UP");
      begin
         Put ("Alt" & Altitude'Image & " m: ");

         if Altitude < Terrain_Limit then
            Put ("TERRAIN");
         elsif Altitude < Low_Limit then
            Put ("LOW");
         elsif Altitude < Cruise_Limit then
            Put ("CRUISE");
         else
            Put ("HIGH");
         end if;

         Put_Line (", gear " & Gear);
      end;
   end loop;
end Ex01_Altitude_Alert;
```

With `Last_Step = 9`, the build is silent: the altitude is computed inside the loop and
GNAT does not follow it. The tenth iteration (`Step = 9`) computes 2 250 in the base type,
and the range check fails when `Altitude` is initialized:

```
raised CONSTRAINT_ERROR : ex01_altitude_alert.adb:21 range check failed
```

</details>

<details>
<summary>Exercise 2 — Track report</summary>

```ada
--  Reports each radar track status with exhaustive case statements
with Ada.Text_IO;
use Ada.Text_IO;

procedure Ex02_Track_Report is
   type Track_Status is (Tentative, Confirmed, Coasting, Lost);
begin
   Put_Line ("TRACK REPORT");

   for Status in Track_Status loop
      declare
         Code : constant String :=
           (case Status is
              when Tentative            => "TNT",
              when Confirmed | Coasting => "TRK",
              when Lost                 => "LST");
      begin
         Put (Status'Image & " [" & Code & "]: ");

         case Status is
            when Tentative =>
               Put_Line ("waiting for confirmation");
            when Confirmed =>
               Put_Line ("tracking");
            when Coasting =>
               Put_Line ("tracking, no recent plot");
            when Lost =>
               Put_Line ("dropped");
         end case;
      end;
   end loop;
end Ex02_Track_Report;
```

Adding `Jammed` gives one `missing case value: "Jammed"` error per `case`: the compiler lists
every place to update. With `when others`, the build would be silent and a jammed track would
be handled as a generic case.

</details>

<details>
<summary>Exercise 3 — Heading turns and forbidden sector</summary>

```ada
--  Applies a sequence of turns to a radar heading,
--  aborting in a forbidden sector
with Ada.Text_IO;
use Ada.Text_IO;

procedure Ex03_Heading_Turns is
   type Heading_Deg is mod 360;
   subtype Forbidden_Sector is Heading_Deg range 180 .. 269;

   Start_Heading : constant Heading_Deg := 10;
   Turn_Count    : constant Positive    := 5;

   Heading : Heading_Deg := Start_Heading;
begin
   Put_Line ("HEADING TURNS");
   Put_Line ("Start:" & Heading'Image);

   for Turn_Number in 1 .. Turn_Count loop
      declare
         Turn : constant Integer :=
           (case Turn_Number is
              when 1 => -30,
              when 2 => 400,
              when 3 => -725,
              when 4 => 190,
              when 5 => 45);
      begin
         Heading := Heading + Heading_Deg'Mod (Turn);

         Put_Line ("Turn" & Turn_Number'Image & ":" & Turn'Image & " ->"
           & Heading'Image);

         if Heading in Forbidden_Sector then
            Put_Line ("FORBIDDEN SECTOR, TURNS ABORTED");
            exit;
         end if;
      end;
   end loop;

   Put_Line ("Final heading:" & Heading'Image);
end Ex03_Heading_Turns;
```

`Turn_Count` is a static constant, so the loop parameter belongs to the static range `1 .. 5`
and the `case` needs no `others`. Running six turns without changing the `case` fails at
compile time with `missing case value: 6`. The alert must be printed before leaving, so
`if … exit; end if;` is used instead of `exit when`.

</details>

<details>
<summary>Exercise 4 — Salvo control</summary>

```ada
--  Fires salvos at successive targets until the magazine is empty
with Ada.Text_IO;
use Ada.Text_IO;

procedure Ex04_Salvo_Control is
   type Missile_Count is range 0 .. 8;

   Loaded_Missiles : constant Missile_Count := 8;
   Target_Count    : constant Positive      := 3;

   Remaining_Missiles : Missile_Count := Loaded_Missiles;
   Engaged_Targets    : Natural       := 0;
begin
   Put_Line ("SALVO CONTROL");
   Put_Line ("Loaded:" & Remaining_Missiles'Image);

   Engagement : for Target in 1 .. Target_Count loop
      declare
         Missiles_Needed : constant Positive :=
           (case Target is
              when 1 => 2,
              when 2 => 3,
              when 3 => 4);

         Shot : Natural := 0;
      begin
         while Shot < Missiles_Needed loop
            Shot := Shot + 1;

            if Remaining_Missiles = 0 then
               Put_Line ("MAGAZINE EMPTY, ENGAGEMENT STOPPED");
               exit Engagement;
            end if;

            Remaining_Missiles := Remaining_Missiles - 1;

            Put_Line ("Target" & Target'Image & ": shot" & Shot'Image
              & ", remaining" & Remaining_Missiles'Image);
         end loop;

         Engaged_Targets := Engaged_Targets + 1;
      end;
   end loop Engagement;

   Put_Line ("Targets fully engaged:" & Engaged_Targets'Image);
end Ex04_Salvo_Control;
```

The magazine is tested **before** each shot, so `Remaining_Missiles` never goes below 0.
`exit Engagement` skips the increment of `Engaged_Targets`, so the third target is not counted.
Loading 9 missiles is reported at compile time, because the value is a static constant:

```
ex04_salvo_control.adb:8:48: warning: value not in range of type "Missile_Count" defined at line 6
ex04_salvo_control.adb:8:48: warning: Constraint_Error will be raised at run time
```

`compile_checks = "Errors"` turns this warning into a build failure.

</details>
