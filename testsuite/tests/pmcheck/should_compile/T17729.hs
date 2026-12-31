{-# LANGUAGE PatternSynonyms #-}
{-# OPTIONS_GHC -fforce-recomp #-} module Main where

import Prelude
incomplete :: Maybe a -> Bool
incomplete ma = case (ma, ()) of
  (Nothing, _) -> False

pattern Pat :: a -> b -> (a, b)
pattern Pat a b = (a, b)

main :: IO ()
main = print $ incomplete (Just ())
