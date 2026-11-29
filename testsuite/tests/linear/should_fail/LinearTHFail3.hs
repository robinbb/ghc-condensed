{-# LANGUAGE GADTs #-}
{-# LANGUAGE LinearTypes #-}
{-# LANGUAGE TemplateHaskell #-}

module LinearTHFail3 where

import Prelude  -- prelude-imports: no dump; list the names by hand

$([d| data T where { MkT :: Int %m -> T } |])
