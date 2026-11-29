{-# LANGUAGE TypeFamilies, GADTs #-}

module T14045 where

import Data.Bool (Bool(False, True))

import Data.Kind

data family Sing (a :: k)
data instance Sing :: Bool -> Type where
  SFalse :: Sing False
  STrue  :: Sing True
