{-# OPTIONS_GHC -O0 #-}
-- See Note [Borrowed nursery chunks] in rts/sm/Storage.c. All the work is on
-- capability 0, so it uses up the nursery chunks of its own node and borrows
-- those of the other. A thread evaluates a deep nest of thunks and waits at the
-- bottom; killing it makes the rts freeze every level (raiseAsync), one
-- allocation after another without a heap check, which adds blocks to a chunk
-- that is used up. With -G1 the chunks grow with the live data and keep them.
-- The assertions of the debug rts check the node of every block.
module Main (main) where
import Prelude
import Control.Concurrent
import Control.Monad (foldM)
import System.Environment (getArgs)
import System.IO.Unsafe (unsafePerformIO)

plus :: Int -> Int -> Int
plus a b = b + a
{-# NOINLINE plus #-}

main :: IO ()
main = do
  [rounds, depth] <- map read <$> getArgs
  done <- newEmptyMVar
  _ <- forkOn 0 (foldM (once depth) [] [1 .. rounds] >>= putMVar done)
  kept <- takeMVar done
  print (length kept, sum (map sum kept))

-- One thread killed, and every fourth time some more live data.
once :: Int -> [[Int]] -> Int -> IO [[Int]]
once depth kept i = do
  reached <- newEmptyMVar
  never <- newEmptyMVar
  let bottom = unsafePerformIO (putMVar reached () >> takeMVar never)
      nest = foldr plus bottom [1 .. depth]
  victim <- forkOn 0 (nest `seq` pure ())
  takeMVar reached
  let live = [i .. i + 2000 * (1 + i `mod` 7)]
  _ <- pure $! sum live
  killThread victim
  _ <- tryPutMVar never 0
  pure (if i `mod` 4 == 0 then live : kept else kept)
