import Prelude (fromInteger)
import Data.List (map, scanl, sum, zipWith)
import Data.Function ((.))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)
import Prelude (Num((+)), undefined)
import Data.Bits (bit)

main :: IO ()
main = putStrLn (show (f undefined))

f :: [Int] -> Int
f = sum . zipWith ((+) . bit) [0..] . map undefined . scanl undefined undefined
