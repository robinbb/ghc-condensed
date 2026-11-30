{-# LANGUAGE OverloadedLists #-}
{-# LANGUAGE OverloadedStrings #-}

module Text.Pandoc.Readers.Typst.Parsing
  ( P,
    PState(..),
    defaultPState,
    pTok,
    pWithContents,
    ignored,
    getField,
    chunks,
  )
where
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import GHC.IsList (fromList, fromListN, toList)
import Prelude (fromInteger, fromRational, negate)
import Data.List (drop, reverse, take)
import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool)
import Data.Function (($), (.))
import Control.Monad (MonadFail)
import Control.Applicative (Applicative(pure))
import Data.Int (Int)
import Data.Monoid (Monoid(mempty))
import Text.Show (Show(show))
import Control.Monad (MonadPlus)
import Control.Monad.Reader (lift)
import Data.Default (def)
import qualified Data.Foldable as F
import qualified Data.Map as M
import Data.Maybe (fromMaybe)
import Data.Sequence (Seq)
import Data.Set (Set)
import qualified Data.Set as Set
import Data.Text (Text)
import Text.Parsec
    ( ParsecT, getInput, setInput, tokenPrim )
import Typst.Types
    ( Identifier, Content(Elt), FromVal(..), Val(VNone) )
import Text.Pandoc.Class.PandocMonad ( PandocMonad, report )
import Text.Pandoc.Logging (LogMessage(..))
import Text.Pandoc.Options (ReaderOptions)
import Text.Pandoc.Parsing.Capabilities
    ( HasReaderOptions(..), HasIdentifierList(..), HasLogMessages(..) )
import Text.Pandoc.Definition

data PState = PState
        { sLabels :: Set Text
        , sMeta :: Meta
        , sOptions :: ReaderOptions
        , sIdentifiers :: Set Text
        , sLogMessages :: [LogMessage] }
        deriving (Show)

instance HasReaderOptions PState where
  extractReaderOptions = sOptions

instance HasIdentifierList PState where
  extractIdentifierList = sIdentifiers
  updateIdentifierList f st = st{ sIdentifiers = f (sIdentifiers st) }

instance HasLogMessages PState where
  addLogMessage m st = st{ sLogMessages = m : sLogMessages st }
  getLogMessages = reverse . sLogMessages

defaultPState :: PState
defaultPState =
  PState
  { sLabels = Set.empty
  , sMeta = mempty
  , sOptions = def
  , sIdentifiers = Set.empty
  , sLogMessages = [] }

type P m a = ParsecT [Content] PState m a
-- state tracks a list of labels in the document

pTok :: PandocMonad m => (Content -> Bool) -> P m Content
pTok f = tokenPrim show showPos match
  where
    showPos _oldpos (Elt _ (Just pos) _) _ = pos
    showPos oldpos _ _ = oldpos
    match x | f x = Just x
    match _ = Nothing

ignored :: PandocMonad m => Text -> P m ()
ignored msg = lift $ report $ IgnoredElement msg

pWithContents :: PandocMonad m => P m a -> Seq Content -> P m a
pWithContents pa cs = do
  inp <- getInput
  setInput $ F.toList cs
  res <- pa
  setInput inp
  pure res

-- | Get field value from element, defaulting to VNone.
getField ::
  (MonadFail m, MonadPlus m, FromVal a) =>
  Identifier ->
  M.Map Identifier Val ->
  m a
getField name fields = fromVal $ fromMaybe VNone $ M.lookup name fields

-- | Split a list into chunks of a given size. The last chunk may be smaller.
chunks :: Int -> [a] -> [[a]]
chunks _ [] = []
chunks n xs = take n xs : chunks n (drop n xs)
