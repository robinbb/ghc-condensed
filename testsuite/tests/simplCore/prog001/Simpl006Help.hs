module Simpl006Help( forever ) where

import Prelude

forever c  = sequence_ (repeat c)
