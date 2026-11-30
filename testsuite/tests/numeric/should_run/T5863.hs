import Control.Monad ((>>))
import Prelude (fromRational)
import Data.Function (($))
import System.IO (IO, putStrLn)
import Prelude (Double)
import Text.Printf

main :: IO ()
main = do
  putStrLn $ printf "%.1f" (0.45 :: Double)
  putStrLn $ printf "%.1f" (0.55 :: Double)
