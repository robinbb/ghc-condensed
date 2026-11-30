{-# OPTIONS_HADDOCK hide #-}

module System.Console.Docopt.ApplicativeParsec
    (
      module Control.Applicative
    , module Text.ParserCombinators.Parsec
    ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Control.Applicative hiding (optional, (<|>))
import Text.ParserCombinators.Parsec hiding (many)
