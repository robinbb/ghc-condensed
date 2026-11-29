-- !!! exporting a method (but not its class)
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Mod122_A

f :: C a => a -> a
f = m1 
