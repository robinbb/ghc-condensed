{-# LANGUAGE GADTs, ConstraintKinds, ImplicitParams #-}

module T12507 where

import Prelude (fromInteger)

import Data.Int (Int)
import Data.String (String)

data Rec fields where
  Rec :: fields => Rec fields

qn :: Rec fields -> (fields => r) -> r
qn Rec e = e

record :: Rec (?a :: Int, ?b :: String)
record = Rec where ?a=42
                   ?b="hey"

access :: Int
access = qn record ?a
