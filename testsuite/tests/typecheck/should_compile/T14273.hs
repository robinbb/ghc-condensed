module TypeClassConstraintsInformedHoles where

import Data.List ((++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(False, True))
import Data.String (String)
import Text.Show (Show(show))
import Data.Function (const)

-- Make sure that constraints imposed by the call site
-- are handled. See trac #14273
pleaseShow :: Show a => Bool -> a -> Maybe String
pleaseShow False _ = Nothing
pleaseShow True a = const (Just (show _a)) a

k :: String
k = "I fit into the hole in foo!"

foo :: [a] -> String
foo xs = const (show (_h ++ [])) xs
