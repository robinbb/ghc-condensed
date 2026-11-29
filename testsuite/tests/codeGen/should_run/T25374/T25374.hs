import Data.Function (($), (.))
import Text.Show (Show(show))
import System.IO (IO, print)
import T25374A

fieldsSam :: NP xs -> NP xs -> Bool
fieldsSam UNil UNil = True

x :: Bool
x = fieldsSam UNil UNil

