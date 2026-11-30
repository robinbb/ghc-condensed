module T27412 where

import Control.Monad ((>>))

import Data.Bool (Bool(False, True))
import Control.Monad (mapM_)
import System.IO (IO, print)

foo :: IO ()
foo =
  mapM_ (\(x, y) -> do
      print x
      print y)
    [(True, False)]
