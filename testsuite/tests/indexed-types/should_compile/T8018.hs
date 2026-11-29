{-# LANGUAGE TypeFamilies #-}

module T8018 where

import Data.Bool (Bool)

data Foo a = Bar (F a)

type family F a where
  F (Foo a) = Bool