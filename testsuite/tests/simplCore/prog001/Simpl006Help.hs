module Simpl006Help( forever ) where

import Data.List (repeat)
import Control.Monad (sequence_)

forever c  = sequence_ (repeat c)
