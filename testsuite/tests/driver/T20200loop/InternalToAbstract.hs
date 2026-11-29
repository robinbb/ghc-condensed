module InternalToAbstract where

import Control.Monad (Monad)

import Base
import {-# SOURCE #-} Datatypes (getConstructorData)

reify     :: Monad m => QName -> m Definition
reify c = getConstructorData c
