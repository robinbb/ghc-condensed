{-# LANGUAGE Strict #-}
module LinearRecUpd where

import Prelude (fromInteger)

import Data.Int (Int)

nextM :: Env -> Env
nextM e = e{dfsE=0}

data Env = Env {dfsE :: Int}
