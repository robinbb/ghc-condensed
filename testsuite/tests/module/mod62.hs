-- !!! Malformed binding (qualified)
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
x = let M.y = 'a' in M.y
