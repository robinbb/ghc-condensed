{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ExtendedDefaultRules #-}
import Prelude
import Data.String (fromString)
import Shelly
import System.Process (rawSystem)
import Control.Monad (void)
import Data.Text (Text)

default (Text)

main = shelly $ do
  void $ liftIO $ rawSystem "ls" ["--color=auto", "test"]
  run_ "ls" ["--color=auto", "test"]
