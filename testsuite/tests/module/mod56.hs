-- !!! Illegal deriving Ix
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Ix(Ix)
data T = K1 Int | K2 deriving (Eq,Ord,Ix)
