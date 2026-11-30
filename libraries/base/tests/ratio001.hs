import Prelude (fromInteger)
import System.IO (print)
import Prelude ((^))
import Data.Ratio

-- !!! Test that (%) has the right fixity
main = print (2^3%5)
