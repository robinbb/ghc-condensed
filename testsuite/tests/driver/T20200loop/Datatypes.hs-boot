module Datatypes where

import Control.Monad (Monad)

import Base

getConstructorData :: Monad m => QName -> m Definition
