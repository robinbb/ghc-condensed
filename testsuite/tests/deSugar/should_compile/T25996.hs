{-# OPTIONS_GHC -Wall #-}
{-# OPTIONS_GHC -Wno-unused-local-binds #-}
{-# OPTIONS_GHC -Wno-unused-top-binds #-}

import Control.Monad ((>>))
import Prelude (fromInteger)
import Control.Applicative (Applicative(pure))
import System.IO (IO)
import Prelude (Integer)
main :: IO ()
main = do
  pure ()
  where
    biz :: IO ()
    biz = do
      pure (10 :: Integer)
      pure ()

biz' :: IO ()
biz' = do
  pure (10 :: Integer)
  pure ()
