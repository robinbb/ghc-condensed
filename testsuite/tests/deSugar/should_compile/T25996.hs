{-# OPTIONS_GHC -Wall #-}

import Control.Monad ((>>))
import Prelude (fromInteger)
import Control.Applicative (Applicative(pure))
import System.IO (IO)
import Prelude (Integer)
main :: IO ()
main = do
  pure ()
  where
    _biz :: IO ()
    _biz = do
      pure (10 :: Integer)
      pure ()

_biz' :: IO ()
_biz' = do
  pure (10 :: Integer)
  pure ()
