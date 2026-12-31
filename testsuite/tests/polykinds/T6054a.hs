{-# LANGUAGE FunctionalDependencies #-}

module T6054a where

import Prelude

class Bar a (p :: Bool) | a -> p
data Proxy a = Proxy deriving Show
