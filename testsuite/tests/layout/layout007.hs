
{-# LANGUAGE TemplateHaskell #-}

module M where

import Prelude

-- The paren here closes the open-splice - it doesn't match an
-- opening paren

f :: IO ()
f = do print $( [| 'a' |] )

