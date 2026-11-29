import Data.Function (($))
import System.IO (IO, print)
import Data.Typeable

data Ω = Ω

main :: IO ()
main = print $ typeOf Ω
