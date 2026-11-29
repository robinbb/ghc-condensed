{-# LANGUAGE GADTs #-}

module T19107 where

import Text.Show (Show(show))

data T a where
  MkT :: Show a => [a] -> T a

f (MkT x) = show x
