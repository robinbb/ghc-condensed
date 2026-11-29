{-# LANGUAGE GADTs #-}
{-# LANGUAGE LinearTypes #-}
{-# LANGUAGE TemplateHaskell #-}

module LinearTHFail2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

$([d| data T where { MkT :: Int -> T } |])
