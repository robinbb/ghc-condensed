{-# LANGUAGE GADTs #-}

module Main where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool, not)
import Data.Function ((.))
import Control.Monad (Monad((>>=)))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (undefined)

import Data.IORef

data T a where
  Li:: Int -> T Int
  Lb:: Bool -> T Bool
  La:: a -> T a

writeInt:: T a -> IORef a -> IO ()
writeInt v ref = case v of
                   ~(Li _x) -> writeIORef ref (1::Int)

readBool:: T a -> IORef a -> IO ()
readBool v ref = case v of
                   ~(Lb _x) ->
                       readIORef ref >>= (print . not)

tt::T a -> IO ()
tt v = case v of
         ~(Li _x) ->  print "OK"

main = do
        tt (La undefined)
        ref <- newIORef undefined
        writeInt (La undefined) ref
        readBool (La undefined) ref
