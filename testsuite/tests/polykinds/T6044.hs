{-# LANGUAGE TypeFamilies #-}

module T6044 where

import Data.Maybe (Maybe(Just))

type family Foo (a :: k) :: Maybe k
type instance Foo a = Just a
