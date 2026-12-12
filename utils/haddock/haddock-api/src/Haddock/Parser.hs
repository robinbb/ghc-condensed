-- |
-- Module      :  Haddock.Parser
-- Copyright   :  (c) Mateusz Kowalczyk 2013,
--                    Simon Hengel      2013
-- License     :  BSD-like
--
-- Maintainer  :  haddock@projects.haskell.org
-- Stability   :  experimental
-- Portability :  portable
module Haddock.Parser
  ( parseParas
  , parseString
  , parseIdent
  ) where

import Data.String (fromString)
import Prelude (fromInteger)

import qualified Data.List.NonEmpty as NE
import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (otherwise)
import Data.Function ((.))
import Data.Eq (Eq((/=)))
import Data.String (String)

import Data.Text (Text)
import GHC.Data.FastString (fsLit)
import GHC.Data.StringBuffer (stringToStringBuffer)
import GHC.Parser (parseIdentifier)
import GHC.Parser.Lexer (ParseResult (PFailed, POk), ParserOpts, initParserState, unP)
import GHC.Types.Name.Occurrence (occNameString)
import GHC.Types.Name.Reader (RdrName (..))
import GHC.Types.SrcLoc (GenLocated (..), mkRealSrcLoc)

import qualified Documentation.Haddock.Parser as P
import Documentation.Haddock.Types
import Haddock.Types

parseParas :: ParserOpts -> Maybe Package -> Text -> MetaDoc mod (Wrap NsRdrName)
parseParas parserOpts p = overDoc (P.overIdentifier (parseIdent parserOpts)) . P.parseParas p

parseString :: ParserOpts -> Text -> DocH mod (Wrap NsRdrName)
parseString parserOpts = P.overIdentifier (parseIdent parserOpts) . P.parseText

parseIdent :: ParserOpts -> Namespace -> String -> Maybe (Wrap NsRdrName)
parseIdent parserOpts ns str0 =
  case unP parseIdentifier (pstate str1) of
    POk _ (L _ name)
      -- Guards against things like 'Q.--', 'Q.case', etc.
      -- See https://github.com/haskell/haddock/issues/952 and Trac #14109
      | Qual _ occ <- name
      , PFailed{} <- unP parseIdentifier (pstate (occNameString occ)) ->
          Nothing
      | otherwise ->
          Just (wrap (NsRdrName ns name))
    PFailed{} -> Nothing
  where
    realSrcLc = mkRealSrcLoc (fsLit "<unknown file>") 0 0
    pstate str = initParserState parserOpts (stringToStringBuffer str) realSrcLc
    (wrap, str1) = case str0 of
      '(' : (c : cs)
        | c /= ','
        , c /= ')' -> -- rule out tuple names
            (Parenthesized, NE.init (c NE.:| cs))
      '`' : (c : cs) -> (Backticked, NE.init (c NE.:| cs))
      _ -> (Unadorned, str0)
