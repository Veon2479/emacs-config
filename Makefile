clean:
	rm -r ./eln-cache ./elpa ./etc ./tmp ./tree-sitter ./var

clear-plasma-caches:
	rm ~/.config/Trolltech.conf
	rm -rf ~/.cache
	kbuildsycoca6 --noincremental

install-desktop:
	ln -sf $(CURDIR)/emacsclient.desktop ~/.local/share/applications/emacsclient.desktop
	ln -sf $(CURDIR)/emacsclient.desktop ~/.local/share/applications/emacs.desktop
	kbuildsycoca6
