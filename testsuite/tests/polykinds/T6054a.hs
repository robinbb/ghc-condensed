{-# LANGUAGE FunctionalDependencies #-}

module T6054a where

import Data.Bool (Bool)
import Text.Show (Show)

class Bar a (p :: Bool) | a -> p
data Proxy a = Proxy deriving Show
