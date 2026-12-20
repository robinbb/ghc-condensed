module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand
import Foo

main :: IO ()
main = putStrLn $ "Result = " ++ show foo
