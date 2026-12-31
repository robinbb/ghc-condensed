module Main where
import Prelude
import Mid
import Callee ()

main :: IO ()
main = print (f (1 :: Int))
