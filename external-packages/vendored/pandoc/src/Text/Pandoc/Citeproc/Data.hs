{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
module Text.Pandoc.Citeproc.Data
  (biblatexStringMap)
where
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import Prelude (fromInteger, fromRational, negate)
import Data.List (foldr, length, map)
import Data.Either (Either(Right))
import Data.Function (id, ($))
import Data.Eq (Eq((/=)))
import Data.Ord (Ord((>)))
import Data.Monoid (Monoid(mempty))
import System.IO (FilePath)
import Data.FileEmbed
import Data.ByteString (ByteString)
import qualified Data.Map as M
import qualified Data.Text.Encoding as TE
import qualified Data.Text as T
import Data.Text (Text)
import Text.Pandoc.Citeproc.Util (toIETF)
import Text.Collate.Lang (Lang(..), parseLang)

biblatexLocalizations :: [(FilePath, ByteString)]
biblatexLocalizations = $(embedDir "citeproc/biblatex-localization")

-- biblatex localization keys, from files at
-- http://github.com/plk/biblatex/tree/master/tex/latex/biblatex/lbx
biblatexStringMap :: M.Map Text (M.Map Text (Text, Text))
biblatexStringMap = foldr go mempty biblatexLocalizations
 where
  go (fp, bs) =
    let ls = T.lines $ TE.decodeUtf8 bs
     in case parseLang (toIETF $ T.takeWhile (/= '.') $ T.pack fp) of
          Right lang | length ls > 4
            -> M.insert (langLanguage lang)
                        (toStringMap $ map (T.splitOn "|") ls)
          _ -> id
  toStringMap = foldr go' mempty
  go' [term, x, y] = M.insert term (x, y)
  go' _ = id
