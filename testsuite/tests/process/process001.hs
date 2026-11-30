{-# OPTIONS -cpp #-}
import Control.Monad ((>>=))
import Data.Maybe (Maybe(Just, Nothing))
import Control.Monad (Monad(return, (>>)))
import System.IO
import System.Process

test = do
  h <- openFile "process001.out" WriteMode
  ph <- runProcess "ls" [] Nothing Nothing Nothing (Just h) Nothing
  waitForProcess ph

main = test >> test >> return ()
