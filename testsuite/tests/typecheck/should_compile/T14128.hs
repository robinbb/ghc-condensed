module T14128 where

import Text.Show (Show(show))

import T14128Type
import {-# SOURCE #-} T14128a ()

instance Show AType where
    show AType = "hello"
