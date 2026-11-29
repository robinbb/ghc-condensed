module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import qualified MyLib (someFunc)

#ifdef FOO
main :: IO ()
main = do
  putStrLn "Hello, Haskell!"
  MyLib.someFunc
#endif
