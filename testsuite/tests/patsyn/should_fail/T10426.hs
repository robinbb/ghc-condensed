{-# LANGUAGE PatternSynonyms, ViewPatterns, EmptyCase #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
pattern Id <- (id -> _) where
