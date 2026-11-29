{-# LANGUAGE UndecidableInstances #-}
module Tc173b where

import Data.Maybe (Maybe(Just))

import Tc173a

is :: ()
is = isFormValue (Just "")