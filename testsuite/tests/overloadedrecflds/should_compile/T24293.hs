{-# LANGUAGE TemplateHaskell #-}
module T24293 where
import Control.Monad ((>>=))
import Data.Function (($))
import Control.Applicative (Applicative(pure))
import Data.Int (Int)
import Text.Show (Show(show))
import Language.Haskell.TH

data Cheval = Cheval { hibou :: Int }

name = $(do
  n <- lookupValueName "hibou"
  pure $ LitE $ StringL $ show n)
