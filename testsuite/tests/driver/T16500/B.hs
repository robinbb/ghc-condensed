module B where

import Prelude

import A (message)

main :: IO ()
main = do
    putStrLn message
