{-# LANGUAGE BangPatterns          #-}
{-# LANGUAGE OverloadedStrings     #-}
{- |
   Module      : Text.Pandoc.Readers.HTML.Parsing
   Copyright   : Copyright (C) 2006-2024 John MacFarlane
   License     : GNU GPL, version 2 or above

   Maintainer  : John MacFarlane <jgm@berkeley.edu>
   Stability   : alpha
   Portability : portable

Parsing functions and utilities.
-}
module Text.Pandoc.Readers.HTML.Parsing
  ( TagOmission (..)
  , pInTags
  , pInTags'
  , pInTag
  , pInTagWithAttribs
  , pAny
  , pCloses
  , pSatisfy
  , pBlank
  , matchTagClose
  , matchTagOpen
  , isSpace
  , maybeFromAttrib
  , toAttr
  , toStringAttr
  )
where

import Control.Monad ((>>=), (>>))
import Data.String (fromString)

import Data.List (elem, filter, lookup)
import Data.Maybe (Maybe(Just, Nothing))
import Data.Tuple (snd)
import Data.Bool (Bool(False, True), otherwise, (&&), (||))
import Data.Char (Char)
import Data.Function (const, id, ($), (.))
import Data.Functor (Functor(fmap), (<$>))
import Control.Monad (Monad(return))
import Data.Eq (Eq((/=), (==)))
import Data.Semigroup (Semigroup((<>)))
import Data.Monoid (Monoid(mconcat, mempty))

import Control.Monad (void, mzero, mplus)
import Data.Maybe (fromMaybe)
import Data.Text (Text)
import Text.HTML.TagSoup
  ( Attribute, Tag (..), isTagOpen, isTagClose, (~==) )
import Text.Pandoc.Class.PandocMonad (PandocMonad (..))
import Text.Pandoc.Definition (Attr)
import Text.Pandoc.Parsing
  ( (<|>), eof, lookAhead, manyTill, newPos, option, optional
  , skipMany, try)
import Text.Parsec.Prim (mkPT, Consumed (..), Reply (..), State (..))
import Text.Parsec.Error (Message (SysUnExpect), newErrorMessage,
                          newErrorUnknown)
import Text.Pandoc.Readers.HTML.TagCategories
import Text.Pandoc.Readers.HTML.Types
import Text.Pandoc.Shared (tshow)
import Text.Pandoc.XML (html5Attributes, html4Attributes, rdfaAttributes)
import qualified Data.Set as Set
import qualified Data.Text as T

-- | Whether no tag, the closing tag, or both tags can be omitted.
data TagOmission
  = TagsRequired       -- ^ Opening and closing tags are both required
  | ClosingTagOptional -- ^ The closing tag can be omitted
  | TagsOmittable      -- ^ Both tags, opening and closing, can be omitted.
  deriving (Eq)

pInTags :: (PandocMonad m, Monoid a) => Text -> TagParser m a -> TagParser m a
pInTags tagtype parser = pInTags' tagtype (const True) parser

pInTags' :: (PandocMonad m, Monoid a)
         => Text
         -> (Tag Text -> Bool)
         -> TagParser m a
         -> TagParser m a
pInTags' tagtype tagtest parser = try $ do
  void $ pSatisfy $ \t -> matchTagOpen tagtype [] t && tagtest t
  mconcat <$> manyTill parser (pCloses tagtype <|> eof)

pInTag :: PandocMonad m
       => TagOmission    -- ^ Whether some tags can be omitted
       -> Text           -- ^ @tagtype@ Tag name
       -> TagParser m a  -- ^ @p@ Content parser
       -> TagParser m a
pInTag tagOmission tagtype = fmap snd . pInTagWithAttribs tagOmission tagtype

-- | Returns the contents of a tag together with its attributes; parses
-- @p@, preceded by an opening tag (optional if TagsOmittable) and
-- followed by a closing tag (optional unless TagsRequired).
pInTagWithAttribs :: PandocMonad m
                  => TagOmission    -- ^ Whether some tags can be omitted
                  -> Text           -- ^ @tagtype@ Tag name
                  -> TagParser m a  -- ^ @p@ Content parser
                  -> TagParser m ([Attribute Text], a)
pInTagWithAttribs tagOmission tagtype p = try $ do
  let openingOptional = tagOmission == TagsOmittable
  let closingOptional = tagOmission /= TagsRequired
  skipMany pBlank
  attribs <- (if openingOptional then option [] else id)
             (getAttribs <$> pSatisfy (matchTagOpen tagtype []))
  skipMany pBlank
  x <- p
  skipMany pBlank
  (if closingOptional then optional else void) $
    pSatisfy (matchTagClose tagtype)
  skipMany pBlank
  return (attribs, x)
  where
    getAttribs = \case
      TagOpen _ attribs -> attribs
      _                 -> []

pCloses :: PandocMonad m => Text -> TagParser m ()
pCloses tagtype = try $ do
  t <- lookAhead $ pSatisfy $ \tag -> isTagClose tag || isTagOpen tag
  case t of
       (TagClose t') | t' == tagtype -> void pAny
       (TagClose "th") | tagtype == "td" -> void pAny -- see #9090
       (TagClose "td") | tagtype == "th" -> void pAny
       (TagOpen t' _) | t' `closes` tagtype -> return ()
       (TagClose "ul") | tagtype == "li" -> return ()
       (TagClose "ol") | tagtype == "li" -> return ()
       (TagClose "dl") | tagtype == "dd" -> return ()
       (TagClose "table") | tagtype == "td" -> return ()
       (TagClose "table") | tagtype == "th" -> return ()
       (TagClose "table") | tagtype == "tr" -> return ()
       (TagClose "td") | tagtype `Set.member` blockHtmlTags -> return ()
       (TagClose "th") | tagtype `Set.member` blockHtmlTags -> return ()
       (TagClose t') | tagtype == "p" && t' `Set.member` blockHtmlTags
                                            -> return () -- see #3794
       _ -> mzero

pBlank :: PandocMonad m => TagParser m ()
pBlank = void $ pSatisfy isBlank
 where
  isBlank (TagText t) = T.all isSpace t
  isBlank (TagComment _) = True
  isBlank _ = False

-- | Skip any 'TagPosition' tokens (using them to update the source
-- position), then consume the next tag if it satisfies the predicate.
-- Fails without consuming input otherwise.  Implemented as a single
-- parsec primitive, since this is the hottest spot of the HTML reader.
pSatisfy :: PandocMonad m => (Tag Text -> Bool) -> TagParser m (Tag Text)
pSatisfy f = mkPT $ \(State inp pos u) ->
  let go !pos' toks =
        case toks of
          TagPosition r c : rest -> go (newPos "input" r c) rest
          t : rest
            | f t -> Consumed (return
                       (Ok t (State rest pos' u) (newErrorUnknown pos')))
          _ -> Empty (return (Error
                 (newErrorMessage (SysUnExpect (descr toks)) pos')))
  in return (go pos inp)
 where
  descr []    = ""
  descr (t:_) = T.unpack (tshow t)

matchTagClose :: Text -> (Tag Text -> Bool)
matchTagClose t = (~== TagClose t)

matchTagOpen :: Text -> [(Text, Text)] -> (Tag Text -> Bool)
matchTagOpen t as = (~== TagOpen t as)

pAny :: PandocMonad m => TagParser m (Tag Text)
pAny = pSatisfy (const True)

isSpace :: Char -> Bool
isSpace ' '  = True
isSpace '\t' = True
isSpace '\n' = True
isSpace '\r' = True
isSpace _    = False

-- taken from HXT and extended
-- See http://www.w3.org/TR/html5/syntax.html sec 8.1.2.4 optional tags
closes :: Text -> Text -> Bool
-- One equation with a boolean guard per rule, the literals compared: the
-- pattern-match checker expands a string literal pattern per character,
-- and the rules as patterns needed more models than -fmax-pmcheck-models
-- allows, an error in this compiler.
t1 `closes` t2
  | t2 == "body" = False
  | t2 == "html" = False
  | t1 == "body" && t2 == "head" = True
  | t1 == "a" && t2 == "a" = True
  | t1 == "li" && t2 == "li" = True
  | t1 == "th" && t2 `elem` ["th","td"] = True
  | t1 == "td" && t2 `elem` ["th","td"] = True
  | t1 == "tr" && t2 `elem` ["th","td","tr","colgroup"] = True
  | t1 == "dd" && t2 `elem` ["dt", "dd"] = True
  | t1 == "dt" && t2 `elem` ["dt","dd"] = True
  | t1 == "rt" && t2 `elem` ["rb", "rt", "rtc"] = True
  | t1 == "col" && t2 == "col" = True
  | t1 == "colgroup" && t2 == "col" = True
  | t1 == "optgroup" && t2 == "optgroup" = True
  | t1 == "optgroup" && t2 == "option" = True
  | t1 == "option" && t2 == "option" = True
  -- https://html.spec.whatwg.org/multipage/syntax.html#optional-tags
  | t2 == "p" && t1 `elem` ["address", "article", "aside", "blockquote",
     "dir", "div", "dl", "fieldset", "footer", "form", "h1", "h2", "h3", "h4",
     "h5", "h6", "header", "hr", "main", "menu", "nav", "ol", "p", "pre", "section",
     "table", "ul"] = True
  | t2 == "meta" = True
  | t1 == "form" && t2 == "form" = True
  | t1 == "label" && t2 == "label" = True
  | t1 == "map" && t2 == "map" = True
  | t1 == "object" && t2 == "object" = True
  | t2 `elem` ["option","style","script","textarea","title"] = True
  | t2 == "select" && t1 /= "option" = True
  | t1 == "thead" && t2 == "colgroup" = True
  | t1 == "tfoot" && t2 `elem` ["thead","colgroup"] = True
  | t1 == "tbody" && t2 `elem` ["tbody","tfoot","thead","colgroup"] = True
  | t1 `elem` ["h1","h2","h3","h4","h5","h6","dl","ol","ul","table","div","main","p"] &&
    t2 `elem` ["h1","h2","h3","h4","h5","h6","p" ] = True -- not "div" or "main"
  | t1 `Set.member` blockTags &&
    t2 `Set.notMember` blockTags &&
    t2 `Set.notMember` eitherBlockOrInline = True
  | otherwise = False

toStringAttr :: [(Text, Text)] -> [(Text, Text)]
toStringAttr = go mempty
  where
   go :: Set.Set Text -> [(Text, Text)] -> [(Text, Text)]
   go _ [] = []
   go seen ((x,y):rest)
     -- prevent duplicate attributes; the first one wins:
     | x' `Set.member` seen = go seen rest
     | otherwise = (x', y) : go (Set.insert x' seen) rest
    where x' = normalizeName x
   -- treat xml:lang as lang
   normalizeName "xml:lang" = "lang"
   -- strip data- prefix unless the bare name is a standard attribute
   normalizeName x =
     case T.stripPrefix "data-" x of
       Just x' | x' `Set.notMember` standardAttrs -> x'
       _ -> x
   standardAttrs = html5Attributes <> html4Attributes <> rdfaAttributes

-- Unlike fromAttrib from tagsoup, this distinguishes
-- between a missing attribute and an attribute with empty content.
maybeFromAttrib :: Text -> Tag Text -> Maybe Text
maybeFromAttrib name (TagOpen _ attrs) = lookup name attrs
maybeFromAttrib _ _ = Nothing

mkAttr :: [(Text, Text)] -> Attr
mkAttr attr = (attribsId, attribsClasses, attribsKV)
  where attribsId = fromMaybe "" $ lookup "id" attr `mplus` lookup "name" attr
        attribsClasses = T.words (fromMaybe "" $ lookup "class" attr) <> epubTypes
        attribsKV = filter (\(k,_) -> k /= "class" && k /= "id" && k /= "name")
                           attr
        epubTypes = T.words $ fromMaybe "" $ lookup "epub:type" attr

toAttr :: [(Text, Text)] -> Attr
toAttr = mkAttr . toStringAttr
