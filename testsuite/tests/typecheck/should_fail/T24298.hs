{-# LANGUAGE ImplicitParams, MagicHash #-}
module T24298 where

import Data.Bool (Bool(True))

f = let ?foo = 4# in True
