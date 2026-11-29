{-# LANGUAGE GADTs #-}

module T17646 where

import Data.Bool (Bool(False, True))

data T a where
  A :: T True
  B :: T False

g :: ()
g | B <- A = ()
