module Main (main) where

import Prelude
import Control.Exception (mask_)
import System.Process (CreateProcess(env), proc, readCreateProcessWithExitCode)

-- 'createProcess' runs masked, and a stack overflow in a masked thread is
-- deferred by the runtime without growing the stack, so the thread never
-- finishes. The environment and the arguments must therefore be passed
-- with constant stack: 2000 of each, in a program whose stack limit is
-- 1 KB (-with-rtsopts=-K1K), once nested one allocation per string and
-- livelocked here.
main :: IO ()
main = do
  let n = 2000 :: Int
      vars = [("V" ++ show i, show i) | i <- [1 .. n]]
      args = ["-c", "echo \"$V2000\" $#", "sh"] ++ map show [1 .. n]
  (code, out, err) <- mask_ $
    readCreateProcessWithExitCode (proc "/bin/sh" args) { env = Just vars } ""
  print code
  putStr out
  putStr err
