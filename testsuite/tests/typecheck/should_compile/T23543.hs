{-# LANGUAGE TypeFamilies #-}
module T23543 where

import Data.Maybe (Maybe(Nothing))

type N :: forall a. Maybe a
type N = ('Nothing :: forall a. Maybe a)

type L :: forall a. [a]
type L = ('[] :: forall a. [a])
