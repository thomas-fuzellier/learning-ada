--  Applies a sequence of turns to a radar heading,
--  aborting in a forbidden sector
with Ada.Text_IO;
use Ada.Text_IO;

procedure Ex03_Heading_Turns is
   type Heading_Deg is mod 360;
   subtype Forbidden_Sector is Heading_Deg range 180 .. 269;

   Start_Heading : constant Heading_Deg := 10;
   Heading : Heading_Deg := Start_Heading;

   Turn_1 : constant Integer  := -30;
   Turn_2 : constant Positive := 400;
   Turn_3 : constant Integer  := -725;
   Turn_4 : constant Positive := 190;
   Turn_5 : constant Positive := 45;

   Nb_Turns : constant Positive := 5;
begin
   Put_Line ("HEADING TURNS");
   Put_Line ("Start:" & Heading'Image);

   for Turns in 1 .. Nb_Turns loop

      if Heading >= Forbidden_Sector'First and
          then Heading <= Forbidden_Sector'Last
      then
         Put_Line ("FORBIDDEN SECTOR, TURNS ABORTED");
      else
         Put ("Turn" & Turns'Image & ":");

         case Turns is
            when 1 => Put (Turn_1'Image & " ->");
               Heading := Heading + Heading_Deg'Mod (Turn_1);
               Put_Line (Heading'Image);
            when 2 => Put (Turn_2'Image & " ->");
               Heading := Heading + Heading_Deg'Mod (Turn_2);
               Put_Line (Heading'Image);
            when 3 => Put (Turn_3'Image & " ->");
               Heading := Heading + Heading_Deg'Mod (Turn_3);
               Put_Line (Heading'Image);
            when 4 => Put (Turn_4'Image & " ->");
               Heading := Heading + Heading_Deg'Mod (Turn_4);
               Put_Line (Heading'Image);
            when 5 => Put (Turn_5'Image & " ->");
               Heading := Heading + Heading_Deg'Mod (Turn_5);
               Put_Line (Heading'Image);
         end case;

      end if;

   end loop;

   Put_Line ("Final heading:" & Heading'Image);
end Ex03_Heading_Turns;
