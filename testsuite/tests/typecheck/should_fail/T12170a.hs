{-# LANGUAGE TypeFamilies #-}
{-# OPTIONS_GHC -fdefer-out-of-scope-variables #-}

module T12170a where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Function ((.))
import Control.Monad (Monad((>>=)))
import Control.Applicative (Applicative(pure))
import System.IO (IO)

-- import Control.Monad  -- comment this out to cause error
import Data.Kind (Type)
import Data.IORef

class MonadRef m where
    type Ref m :: Type -> Type
    newRef :: a -> m (Ref m a)
    readRef :: Ref m a -> m a

instance MonadRef IO where
    type Ref IO = IORef
    newRef = newIORef
    readRef = readIORef

foo :: IO ()
foo = newRef (pure ()) >>= join . readRef
