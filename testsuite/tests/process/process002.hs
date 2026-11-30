{-# OPTIONS -cpp #-}
import Control.Monad ((>>), (>>=))
import Data.Maybe (Maybe(Just, Nothing))
import Control.Monad (Monad(return))
import System.Process
import System.IO

main = do
  h <- openFile "process002.out" WriteMode
  ph <- runProcess "ls" [] Nothing Nothing Nothing (Just h) (Just h)
  waitForProcess ph
  return ()
