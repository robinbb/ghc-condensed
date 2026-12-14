-- #3263.  A monadic binding that discards a monadic result is an error
-- (GHC-08838, the former -Wwrong-do-bind warning, hard-coded on); one that
-- discards any other non-() result is GHC-81995 (t3).

module T3263 where

import Control.Monad ((>>=))
import Prelude (fromInteger)

import Control.Monad (Monad(return, (>>)))
import Data.Int (Int)

-- No error
t1 :: Monad m => m Int
t1 = do
  return 10

-- No error
t2 :: Monad m => m (m Int)
t2 = return (return 10)

-- Error: discards an m Integer (GHC-81995)
t3 :: Monad m => m (m Int)
t3 = do
  return 10
  return (return 10)

-- Error: discards an m Int in m (GHC-08838)
t4 :: forall m. Monad m => m Int
t4 = do
  return (return 10 :: m Int)
  return 10

-- No error
t5 :: forall m. Monad m => m Int
t5 = do
  _ <- return (return 10 :: m Int)
  return 10

unit :: ()
unit = ()

-- No error
t7 :: forall m. Monad m => m Int
t7 = do
  return unit
  return 10

-- No error
t8 :: Monad m => m Int
t8 = return 10 >> return 10
