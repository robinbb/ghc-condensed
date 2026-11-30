
module Main(main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Model
import Control.Monad
import Test.QuickCheck

main :: IO ()
main =
    forM_ props $ \(name,prop) -> do
        putStrLn $ "Testing " ++ name
        quickCheck prop
