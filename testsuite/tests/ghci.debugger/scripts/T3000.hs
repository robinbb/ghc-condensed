import Prelude (fromInteger)
import Data.Function (($))
import System.IO (IO, putStrLn)
import qualified T3000S as S

main :: IO ()
main = putStrLn $ S.sshow 7
