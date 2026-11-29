module Main where
import Data.Bool (Bool(False, True))
import Data.Function (($))
import System.IO (IO, print)
import X

main :: IO ()
main = print $ case f x of A -> True; B -> False


