module Scene.Type (Scene(..)) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Figure
import Sampler

data Scene
  = Scene { sceneFigures :: [Figure] 
          , sceneCamera  :: Camera
          , sceneWorld   :: World
          }
