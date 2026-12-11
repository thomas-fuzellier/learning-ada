--  Fires salvos at successive targets until the magazine is empty
with Ada.Text_IO;
use Ada.Text_IO;

procedure Ex04_Salvo_Control is
   type Missile_Count is range 0 .. 8;

   Loaded_Missiles : constant Missile_Count := 9;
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
         while Shot /= Missiles_Needed loop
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
