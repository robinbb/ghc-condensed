{-# LANGUAGE DeriveFunctor, MagicHash, UnboxedTuples #-}
module T12399 where

import Data.Functor (Functor)

import GHC.Exts

newtype RmLoopsM a = RmLoopsM { runRmLoops :: Int# -> (# Int#, a #) }
  deriving Functor
