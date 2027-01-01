{-# LANGUAGE TemplateHaskell #-}
-- GHCi reverts the globals of loaded code at every :load, while other threads may
-- run. A global that one of them entered meanwhile fell off the rts's list, so
-- that its value was freed while still in use, and GHCi crashed. See Note
-- [Reverting CAFs while other threads run] in rts/sm/GCAux.c. Only with a static
-- GHC does the rts have such a list: with a dynamic one this cannot fail.
-- No export list: an exported global is not inlined into its one use.
module RevertCAFs where

import Prelude
import Control.Concurrent
import Control.Exception (evaluate)
import Control.Monad
import Language.Haskell.TH
import System.Mem (performMajorGC)

-- As GHCi calls it: through a safe foreign call, so that other threads run.
foreign import ccall safe "revertCAFs" revertCAFs :: IO ()

value :: Int -> [Int]
value n = [n, n + 1, n + 2]
{-# NOINLINE value #-}

-- 4,000 globals, so that it takes a while to revert them all, and the list of
-- them: g0 = value 0; g1 = value 1; ..; globals = [g0, g1, ..]
$(do
    names <- mapM (\i -> newName ("g" ++ show i)) [0 .. 3999 :: Int]
    let define n body = ValD (VarP n) (NormalB body) []
        list = mkName "globals"
        ints = AppT ListT (ConT ''Int)
    return $
      concat [ [SigD n ints, define n (AppE (VarE 'value) (LitE (IntegerL i)))] | (n, i) <- zip names [0 ..] ]
      ++ [SigD list (AppT ListT ints), define list (ListE (map VarE names))])

-- Enters every global, again after each time that they are reverted.
use :: IO Bool
use = and <$> zipWithM (\n g -> (== 3 * n + 3) <$> evaluate (sum g)) [0 ..] globals

test :: Int -> IO ()
test rounds = do
  result <- newEmptyMVar
  stop <- newEmptyMVar
  let user ok = do
        ok' <- use
        running <- isEmptyMVar stop
        if running then user (ok && ok') else putMVar result (ok && ok')
  setNumCapabilities 2 -- so that both threads really run at once
  _ <- forkOn 1 (user True)
  forM_ [1 .. rounds] $ \i -> do
    revertCAFs
    when (i `rem` 10 == 0) performMajorGC
  putMVar stop ()
  ok <- takeMVar result
  putStrLn (if ok then "every value was right" else "a value was wrong")
