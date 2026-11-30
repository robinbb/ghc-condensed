-- !! cg014: main = -42 -- twice: in Float and Double

import Prelude (fromInteger, negate)
import Data.List ((++))
import Text.Show (Show(show))
import System.IO (print)
import Prelude (Double, Float)
main = print ((show ( (-42) :: Float )) ++ " " ++ (show ( (-42) :: Double )) ++ "\n")
