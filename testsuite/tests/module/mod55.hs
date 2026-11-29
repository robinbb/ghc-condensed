-- !!! Illegal deriving Enum 
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
data T = K Int deriving (Enum)
