{-# LANGUAGE CPP #-}
module T7145b ( A.Applicative(pure) ) where

import Prelude

import qualified Control.Applicative as A

pure :: ()
pure = ()
