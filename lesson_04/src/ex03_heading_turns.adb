--  Applies a sequence of turns to a radar heading,
--  aborting in a forbidden sector
with Ada.Text_IO;
use Ada.Text_IO;

procedure Ex03_Heading_Turns is
   type Heading_Deg is mod 360;
   subtype Forbidden_Sector is Heading_Deg range 180 .. 269;

   Start_Heading : constant Heading_Deg := 10;
   Heading : Heading_Deg := Start_Heading;

   Turn_1 : constant Integer := -30;
   Turn_2 : constant Integer := 400;
   Turn_3 : constant Integer := -725;
   Turn_4 : constant Integer := 190;
   Turn_5 : constant Integer := 45;

   Turn_Count : constant Positive := 5;
begin
   Put_Line ("HEADING TURNS");
   Put_Line ("Start:" & Heading'Image);

   for Turn_Number in 1 .. Turn_Count loop
      declare
         Turn : constant Integer :=
            (case Turn_Number  is
               when 1 => Turn_1,
               when 2 => Turn_2,
               when 3 => Turn_3,
               when 4 => Turn_4,
               when 5 => Turn_5);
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
