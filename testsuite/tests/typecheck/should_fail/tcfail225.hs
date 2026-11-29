{-# LANGUAGE GADTs #-}

module TcFail225 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

data T (m :: k -> Type) :: k -> Type where
  MkT :: m a -> T Maybe (m a) -> T m a
