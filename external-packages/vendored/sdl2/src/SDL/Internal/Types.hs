{-# LANGUAGE DeriveGeneric #-}
module SDL.Internal.Types
  ( Joystick(..)
  , GameController(..)
  , Window(..)
  , Renderer(..)
  ) where

import Data.Eq (Eq)
import Data.Ord (Ord)
import Text.Show (Show)

import Data.Data (Data)
import GHC.Generics (Generic)

import qualified SDL.Raw as Raw

newtype Joystick = Joystick { joystickPtr :: Raw.Joystick }
  deriving (Data, Eq, Generic, Ord, Show)

newtype GameController = GameController
  { gameControllerPtr :: Raw.GameController }
  deriving (Data, Eq, Generic, Ord, Show)

newtype Window = Window (Raw.Window)
  deriving (Data, Eq, Generic, Ord, Show)

-- | An SDL rendering device. This can be created with 'SDL.Video.createRenderer'.
newtype Renderer = Renderer Raw.Renderer
  deriving (Data, Eq, Generic, Ord, Show)
