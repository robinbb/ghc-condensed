{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE MagicHash #-}

module T14765 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

fold :: forall rep a (r :: TYPE rep).
          (r -> a -> Proxy# r -> r) -> (Proxy# r -> r) -> [a] -> r
fold _f k [] = k proxy#
fold f k (x : xs) = fold f (f (k proxy#) x) xs
