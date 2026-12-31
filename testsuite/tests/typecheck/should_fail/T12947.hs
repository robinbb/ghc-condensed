{-# OPTIONS_GHC -dcore-lint -fdefer-typed-holes #-}
module T12947 where

import Prelude

import qualified Control.Monad.Fail as Fail

newtype P m a = P { unP :: (a -> IO (m ())) -> IO (m ()) }

instance Functor (P m) where
  fmap = error "fmap: not implemented"

instance Applicative (P m) where
  pure = error "pure: not implemented"
  (<*>) = error "<*>: not implemented"

instance Monad (P m) where
  (>>=) = error ">>=: not implemented"

instance (Fail.MonadFail m) => Fail.MonadFail (P m) where
  fail msg = ContT $ \ _ -> Fail.fail msg
