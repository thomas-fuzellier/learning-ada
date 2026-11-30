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
   Put_Line ("ALTITUDE ALERTE");

   for Step in 0 .. Last_Step loop
      declare
         Altitude : constant Altitude_M :=
            Altitude_M (Step) * Step_M;

         Gear : constant String :=
            (if Altitude < Gear_Down_Limit then "DOWN" else "UP");
      begin
         Put ("Alt" & Altitude'Image & " m: ");

         if Altitude < Terrain_Limit then
            Put ("TERRAIN");
         elsif Altitude < Low_Limit then
            Put ("LOW");
         elsif Altitude < Cruise_Limit then
            Put ("Cruise");
         else
            Put ("HIGH");
         end if;

         Put_Line (", gear " & Gear);
      end;
   end loop;
end Ex01_Altitude_Alert;
