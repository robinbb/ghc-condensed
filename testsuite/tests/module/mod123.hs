-- !!! exporting a field name (but not its type)
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Mod123_A

f :: T -> Int
f x = f1 x
