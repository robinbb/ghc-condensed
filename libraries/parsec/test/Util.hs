
module Util where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List (drop, lines)
import Data.Either (Either(Left, Right))
import Data.Function (($))
import Data.String (String)
import Text.Show (Show(show))

import Text.Parsec
import Text.Parsec.String ( Parser )

-- | Returns the error messages associated
-- with a failed parse.
parseErrors :: Parser a -> String -> [String]
parseErrors p input =
  case parse p "" input of
    Left err ->
      drop 1 $ lines $ show err
    Right{} -> []
