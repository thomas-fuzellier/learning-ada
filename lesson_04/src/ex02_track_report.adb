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
