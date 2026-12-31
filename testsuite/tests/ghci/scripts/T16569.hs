module T16569 where

import Prelude

main :: IO ()
main = putStrLn (case (undefined :: Int) of _ -> undefined)
