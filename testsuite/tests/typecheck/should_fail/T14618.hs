{-# LANGUAGE Haskell2010 #-}

module T14618 where

import Prelude

safeCoerce :: a -> b
safeCoerce = f'
    where
        f :: d -> forall c. d
        f x = x

        f' = f
