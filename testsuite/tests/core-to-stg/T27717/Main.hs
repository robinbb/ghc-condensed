module Main where
import Prelude
import Mid
import Callee ()

main :: IO ()
main = print (g (1 :: Int))
