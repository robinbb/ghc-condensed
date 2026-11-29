{-# LANGUAGE PatternSynonyms #-}
{-# OPTIONS_GHC -fforce-recomp -Wincomplete-patterns #-}

import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(False))
import Data.Function (($))
import System.IO (IO, print)
incomplete :: Maybe a -> Bool
incomplete ma = case (ma, ()) of
  (Nothing, _) -> False

{-# COMPLETE Pat #-}
pattern Pat :: a -> b -> (a, b)
pattern Pat a b = (a, b)

main :: IO ()
main = print $ incomplete (Just ())
