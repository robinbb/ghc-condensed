module ShouldCompile where
import Prelude  -- prelude-imports: no dump; list the names by hand

-- This file contains several non-breaking space characters,
-- aka '\xa0'.  The compiler should recognise these as whitespace.
                          
f = ( + ) 
