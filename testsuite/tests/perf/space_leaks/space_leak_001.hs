
import Prelude (fromInteger)
import Data.List (length)
import Data.Function (($))
import Text.Show (Show(show))
import System.IO (IO, print)
import Prelude (Integer, Num((*)))
import Data.List (foldl')

main :: IO ()
main = print $ length $ show (foldl' (*) 1 [1..100000] :: Integer)
