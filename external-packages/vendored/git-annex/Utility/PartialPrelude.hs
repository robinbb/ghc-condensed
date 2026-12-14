{- Parts of the Prelude are partial functions, which are a common source of
 - bugs.
 -
 - This exports functions that conflict with the prelude, which avoids
 - them being accidentally used.
 -}


module Utility.PartialPrelude (
        Utility.PartialPrelude.read,
        Utility.PartialPrelude.init,
        Utility.PartialPrelude.last,
        Utility.PartialPrelude.readish,
        Utility.PartialPrelude.headMaybe,
        Utility.PartialPrelude.lastMaybe,
        Utility.PartialPrelude.beginning,
        Utility.PartialPrelude.end,
) where

import Data.Maybe (Maybe(Just, Nothing), maybe)
import Data.Function (($), (.))
import Data.String (String)
import Text.Read (Read, reads)
import qualified Prelude (read)

import qualified Data.Maybe
import qualified Data.List.NonEmpty as NE
import Prelude (error)

{- read should be avoided, as it throws an error
 - Instead, use: readish -}
read :: Read a => String -> a
read = Prelude.read

{- init too
 - Instead, use: beginning -}
init :: [a] -> [a]
init = (maybe (error "init: empty list") NE.init . NE.nonEmpty)

{- last too
 - Instead, use: end or lastMaybe -}
last :: [a] -> a
last = (maybe (error "last: empty list") NE.last . NE.nonEmpty)

{- Attempts to read a value from a String.
 -
 - Unlike Text.Read.readMaybe, this ignores some trailing text
 - after the part that can be read. However, if the trailing text looks
 - like another readable value, it fails.
 -}
readish :: Read a => String -> Maybe a
readish s = case reads s of
        ((x,_):_) -> Just x
        _ -> Nothing

{- Like head but Nothing on empty list. -}
headMaybe :: [a] -> Maybe a
headMaybe = Data.Maybe.listToMaybe

{- Like last but Nothing on empty list. -}
lastMaybe :: [a] -> Maybe a
lastMaybe [] = Nothing
lastMaybe v = Just $ maybe (error "last: empty list") NE.last (NE.nonEmpty v)

{- All but the last element of a list.
 - (Like init, but no error on an empty list.) -}
beginning :: [a] -> [a]
beginning [] = []
beginning l = maybe (error "init: empty list") NE.init (NE.nonEmpty l)

{- Like last, but no error on an empty list. -}
end :: [a] -> [a]
end [] = []
end l = [maybe (error "last: empty list") NE.last (NE.nonEmpty l)]
