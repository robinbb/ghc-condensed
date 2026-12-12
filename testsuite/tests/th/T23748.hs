{-# LANGUAGE TemplateHaskell #-}

module T23748 where

$([d| _ ~ _ = ()
      _ @ _ = ()
    |])