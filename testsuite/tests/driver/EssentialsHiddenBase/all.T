test('EssentialsHiddenBase',
     [extra_files(['p/', 'r/', 'Main.hs', 'UserImport.hs', 'NoBase.hs'])],
     makefile_test, [])
