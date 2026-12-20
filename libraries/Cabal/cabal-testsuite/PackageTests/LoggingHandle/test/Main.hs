module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand
import Lib ( libFun )

main :: IO ()
main = putStrLn $ libFun "test-suite"


-- Just something that causes GHC to emit a warning: a missing signature,
-- since an unused or a partial definition is an error with this compiler
unusedTest x = x + (1 :: Int)
