{-# LANGUAGE TypeFamilies, GADTs #-}

module T6036 where

import Data.Maybe (Maybe(Just, Nothing))

data family Sing (a :: k)

data instance Sing (_ :: Maybe _) where
  SNothing :: Sing 'Nothing
  SJust :: Sing b -> Sing ('Just b)

data Nat = Zero | Succ Nat

data instance Sing (_ :: Nat) where
  SZero :: Sing Zero
  SSucc :: Sing n -> Sing (Succ n)

term = SJust SZero
