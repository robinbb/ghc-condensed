{-# LANGUAGE UndecidableInstances #-}
module Tc173b where

import Prelude

import Tc173a

is :: ()
is = isFormValue (Just "")