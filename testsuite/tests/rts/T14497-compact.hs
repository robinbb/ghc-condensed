module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import System.Timeout

fuc :: Integer -> Integer
fuc 0 = 1
fuc n = n * fuc (n - 1)

main :: IO ()
main = do
  let x = fuc 30000
  _ <- timeout 500 (print x)
  print (x > 0)
