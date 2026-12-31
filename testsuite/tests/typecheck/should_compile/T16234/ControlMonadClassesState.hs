module ControlMonadClassesState where

import Prelude

import qualified Control.Monad.Trans.State.Lazy as SL
import ControlMonadClassesCore
import ControlMonadClassesEffects

type instance CanDo (SL.StateT s _) eff = StateCanDo s eff

type family StateCanDo s eff where
  StateCanDo s (EffReader s) = 'True
  StateCanDo _ _ = 'False
