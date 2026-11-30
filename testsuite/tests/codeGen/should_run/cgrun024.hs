-- !!! test super-dictionary grabification
--

import Prelude (fromRational)
import Data.Bool (Bool)
import Data.Eq (Eq((==)))
import Text.Show (Show(show))
import System.IO (putStr)
import Prelude (Double, RealFloat)
main = putStr (show (is_one (1.2::Double)))

is_one :: RealFloat a => a -> Bool

is_one x = x == 1.0
