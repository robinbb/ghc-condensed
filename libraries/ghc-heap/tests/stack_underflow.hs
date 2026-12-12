{-# LANGUAGE RecordWildCards #-}

module Main where

import Prelude (fromInteger)

import Data.List (any, filter, length, map, null, (++))
import Data.Bool (Bool(False), not)
import Data.Eq (Eq((==)))
import Data.Ord (Ord((>=)))
import Text.Show (Show(show))
import System.IO (IO, print)
import Prelude (Num((-)))
import Prelude (error)

import Control.Monad
import Data.Bool (Bool (True))
import GHC.Exts.Heap
import GHC.Exts.Heap.Closures
import GHC.Stack (HasCallStack)
import TestUtils

main = loop 256

{-# NOINLINE loop #-}
loop 0 = Control.Monad.void getStack
loop n = print "x" >> loop (n - 1) >> print "x"

getStack :: HasCallStack => IO ()
getStack = do
  (_, decodedStack) <- getDecodedStack
  assertStackInvariants decodedStack
  assertThat
    "Stack contains underflow frames"
    (== True)
    (any isUnderflowFrame decodedStack)
  assertStackChunksAreDecodable decodedStack
  return ()

isUnderflowFrame :: StackFrame -> Bool
isUnderflowFrame (UnderflowFrame {..}) = tipe info_tbl == UNDERFLOW_FRAME
isUnderflowFrame _ = False

assertStackChunksAreDecodable :: HasCallStack => [StackFrame] -> IO ()
assertStackChunksAreDecodable s = do
  let underflowFrames = filter isUnderflowFrame s
  assertThat
    ("Expect some underflow frames. Got " ++ show (length underflowFrames))
    (>= 2)
    (length underflowFrames)
  let stackFrames = map nextChunkFrames underflowFrames
  assertThat
    "No empty stack chunks"
    (== True)
    ( not (any null stackFrames)
    )
  where
    nextChunkFrames (UnderflowFrame { nextChunk = c }) = ssc_stack c
    nextChunkFrames _ = error "No match in record selector nextChunk"
