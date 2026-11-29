
import Data.Function (($))
import Text.Read (read)
import System.IO (IO, putStrLn)
import Prelude (Float)
import Numeric

main :: IO ()
main = putStrLn $ showFloat (read "" :: Float) ""
