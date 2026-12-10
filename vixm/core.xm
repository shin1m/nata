nata = Module("nata"
utilities = Module("utilities"
do = utilities.do
with = utilities.with
letter = utilities.letter
control = utilities.control
each_code = utilities.each_code
join = utilities.join

bind = @(x, f) f[x
rebind = @(x, f) @(*xs) f[x](*xs
min = @(x, y) x < y ? x : y

Session = Object + @
	$logs
	$undos
	$redos
	$__initialize = @
		$undos = [
		$redos = [
	$begin = @ $logs = [
	$log = @(x) $logs.push(x
	$commit = @(message)
		$redos.clear(
		$undos.push('(message, $logs
		$logs = null
	$replay = @(message, logs)
		$logs = [
		while logs.size() > 0; logs.pop()(
		e = '(message, $logs
		$logs = null
		e
	$cancel = @ $replay(null, $logs
	$undo = @ $redos.push($replay(*$undos.pop(
	$redo = @ $undos.push($replay(*$redos.pop(

KeyMap = Object + @
	$action
	$base
	$map
	$__initialize = @(action, base = null, map = null)
		$action = action
		$base = base
		$map = map || {}
	$__get_at = @(c) try
		$map[c]
	catch Throwable t
		$base[c]
	$get = @ $action || $base && $base.get(
	$more = @ $map.size() > 0 || $base && $base.more(
	$each = @(do)
		f = @(map, lhs) map.map.each(@(k, v)
			s = lhs + String.from_code(k)
			v.action && do(s, v.action
			f(v, s
		f($, ""
	$put = @(s, action)
		map = $
		each_code(s, @(c) :map = try
			map.map[c]
		catch Throwable t
			map.map[c] = KeyMap(null, try
				map.base[c]
			catch Throwable t
		map.action = action
	$remove = @(s)
		map = $
		path = [
		each_code(s, @(c) try
			path.push('(map, c
			:map = map.map[c]
		catch Throwable t
			return
		map.action = null
		while map.map.size() <= 0 && path.size() > 0
			parent = path.pop(
			map = parent[0]
			map.map.remove(parent[1]
			map.action && break
	$merge = @(s)
		map = $
		base = $base
		try
			each_code(s, @(c)
				:map = map.map[c]
				:base = map.base = try
					base[c]
				catch Throwable t
		catch Throwable t

KeyMapAction = Object + @
	$name
	$action
	$__initialize = @(name, action)
		$name = name
		$action = action
	$__string = @ $name
	$__get_at = @(mode) $action[mode]

Maps = Object + @
	$NORMAL
	$VISUAL
	$operator
	$INSERT
	$prompt
	$__initialize = @(normal, visual, operator, insert, prompt)
		$NORMAL = normal
		$VISUAL = visual
		$operator = operator
		$INSERT = insert
		$prompt = prompt

$Buffer = Buffer = Session + @
	Delta = Object + @
		$x
		$xs
		$__initialize = @(x, xs)
			$x = x
			$xs = xs
		$__call = @ $x.replace(*$xs

	$path
	$text
	$marks
	$view
	$selection
	$maps
	$commands
	$saved
	$__initialize = @(path, maps, text, view, selection)
		Session.__initialize[$](
		$path = path
		$text = text
		$marks = [
		for i = 0; i < 26; i = i + 1; $marks.push(null
		$view = view
		$selection = selection
		$maps = Maps(
			KeyMap(null, maps.NORMAL
			KeyMap(null, maps.VISUAL
			KeyMap(null, maps.operator
			KeyMap(null, maps.INSERT
			KeyMap(null, maps.prompt
		$commands = {
		$saved = 0
	$dispose = @
		$selection.dispose(
		$view.dispose(
		$text.dispose(
	restore_mark = @(i, p) @ :$mark_at_position(i, p
	log_marks = @
		for i = 0; i < 26; i = i + 1
			key = $marks[i
			key && $log(restore_mark[$](i, $text.mark_of_key(key)[1
		$log(@ :$log(log_marks[:$
	$begin = @
		Session.begin[$](
		log_marks[$](
	$commit = @(message)
		$log(log_marks[$
		Session.commit[$](message
		$saved < $undos.size() || ($saved = -1
	$modified = @ $saved != $undos.size(
	$mark_saved = @ $saved = $undos.size(
	$_replace = @(p, n, s)
		n > 0 && $text.marks_in_text_range(p + 1, n - 1).each((@(i) $mark_at_position(i, null))[$
		$text.replace(p, n, s
	$replace = @(p, n, s)
		t = $text.slice(p, n
		$log(Delta($, '(p, s.size(), t
		$_replace(p, n, s
		t
	$merge = @(p, n, s)
		m = $logs.size()
		m <= 0 && return $replace(p, n, s
		e = $logs[m - 1]
		e.@ !== Delta && return $replace(p, n, s
		p0 = e.xs[0]
		q0 = p0 + e.xs[1]
		q = p + n
		q < p0 || p > q0 && return $replace(p, n, s
		if q > q0
			x = s.size()
			y = e.xs[2] + $text.slice(q0, q - q0
		else
			x = s.size() + q0 - q
			y = e.xs[2]
		e.xs = p < p0 ? '(p, x, $text.slice(p, p0 - p) + y) : '(p0, p - p0 + x, y)
		$_replace(p, n, s
	$mark_at_position = @(i, p)
		key = $marks[i
		key && $text.unmark_by_key(key
		$marks[i] = p && $text.mark_at_text_with(p, i
	$position_at_mark = @(i)
		key = $marks[i
		key && $text.mark_of_key(key)[1

new_pattern = @(pattern) nata.Pattern(pattern, nata.Pattern.ECMASCRIPT | nata.Pattern.OPTIMIZE

$new = @(host, status, strip, path)
	maps = Maps(
		KeyMap(null
		KeyMap(null
		KeyMap(null
		KeyMap(null
		KeyMap(null
	buffers = [
	add_buffer = @(path, prefix = 0)
		buffer = host.buffer(path, maps, prefix
		buffers.push(buffer
		buffer
	remove_buffer = @(i)
		x = buffers.remove(i
		x === alternate && (:alternate = null
		x === history_buffer && (:history_buffer = null
		x.dispose(
	switch_buffer = @(buffer) if buffer !== :buffer
		:alternate = :buffer
		:buffer = buffer
		:text = buffer.text
		:current = :view = buffer.view
		:selection = buffer.selection
		Mode.rewind(
		buffer
	open_buffer = @(path)
		n = buffers.size(
		switch_buffer(for i = 0;; i = i + 1
			i < n || break add_buffer(path
			x = buffers[i
			x.path == path && break x
	move_to = @(p)
		view.expose(p
		view.position__(p, false
	move_to_line = @(line)
		p = text.line_at(line).from
		view.expose(p
		view.line__(view.row_at_text(p).line
	log_position = @(p) buffer.log(@
		move_to(p
		buffer.log(@ log_position(p
	begin = @(p)
		buffer.begin(
		log_position(p
	commit = @ if buffer.logs
		p = view.position().text
		buffer.log(@ log_position(p
		buffer.commit("edit"
	count = 0
	times = @(f) for n = count > 0 ? count : 1; n > 0; n = n - 1; f(
	forward_n = @(x, limit, n, f)
		y = x + n
		y > limit && (y = limit
		y > x && f(y
	forward = @(x, limit, f) forward_n(x, limit, count > 0 ? count : 1, f
	backward_n = @(x, limit, n, f)
		y = x > limit + n ? x - n : limit
		y < x && f(y
	backward = @(x, limit, f) backward_n(x, limit, count > 0 ? count : 1, f
	current = view
	input = [
	last_input = [
	message = progress = ""
	show_prompt = @(prompt, history, doing, done)
		current = :current
		mode = :mode
		:mode = ModePrompt(prompt, history, doing, @(ok)
			::current = current
			::mode = mode
			done(ok
	history_push = @(history, entry)
		for i = 0; i < history.size()
			if history[i] == entry
				history.remove(i
			else
				i = i + 1
		history.push(entry
	search_loop = @(p, step, wrap)
		wrapped = false
		for n = count > 0 ? count : 1
			match = step(p
			if match.size() <= 0
				match = wrap(
				match.size() > 0 || return
				wrapped = true
			n = n - 1
			n > 0 || return '(match[0], wrapped
			p = match[0].from
	search_forward = @(pattern, p) with(new_pattern(pattern), @(pattern)
		f = @(p) pattern.search(text, p, -1
		search_loop(p, @(p) p < text.size() ? f(p + 1) : '(), @ f(0
	search_last = @(search, limit)
		last = '(
		for m = search.first(0, -1); m.size() > 0 && m[0].from <= limit; m = search.next(); last = m
		last
	search_backward = @(pattern, p) with(new_pattern(pattern), @(pattern) with(nata.Search(text, pattern), @(search)
		f = @(p) search_last(search, p
		search_loop(p, @(p) p > 0 ? f(p - 1) : '(), @ f(text.size(
	search_pattern = null
	search_reverse = false
	search_message = @(reverse, match)
		match || throw Throwable("not found: " + search_pattern
		:message = (reverse ?
			(match[1] ? "continuing at BOTTOM: " : "?") :
			(match[1] ? "continuing at TOP: " : "/")
		) + search_pattern
	search_next = @(reverse) $finish(@
		search_pattern || throw Throwable("no last pattern"
		reverse = search_reverse ^ :reverse
		p = view.position().text
		match = (reverse ? search_backward : search_forward)(search_pattern, p
		search_message(reverse, match
		move_to(match[0].from
	search_history = [
	search = @(reverse)
		p = view.position().text
		pattern = ""
		paint = @(selected) if match
			m = match[0
			selection.paint(m.from, m.count, selected
		show_prompt(reverse ? "?" : "/", search_history
			@
				:pattern = status.slice(1, -1
				paint(false
				try
					:match = pattern.size() > 0 && (reverse ? search_backward : search_forward)(pattern, p
					:error = null
				catch Throwable t
					:match = null
					:error = t
				paint(true
				if match
					move_to(match[0].from
				else
					view.position__(p, false
			bind($, @(ok) !ok ? $reset() : (
				::search_reverse = reverse
				pattern.size() > 0 || return search_next[$](false
				paint(false
				::search_pattern = pattern
				error && throw error
				$finish(@ search_message(reverse, match
	find_letter = null
	find_reverse = false
	find_next = @(reverse)
		find_letter || return $reset(
		reverse = find_reverse ^ reverse
		p = view.position().text
		l = text.line_at_text(p
		limit = reverse ? l.from : l.from + l.count - 1
		d = reverse ? -1 : 1
		for n = count > 0 ? count : 1; p != limit
			p = p + d
			text.slice(p, 1) == find_letter || continue
			n = n - 1
			n > 0 || return $finish(@ view.position__(p, !reverse
		$reset(
	find = @(reverse)
		map_commit = KeyMap(@ find_next[$](false
		do(Object + @
			$__get_at = @(c)
				:::find_letter = String.from_code(c
				:::find_reverse = reverse
				map_commit
			$get = @
			$more = @ true
	hat_pattern = new_pattern("\\S"
	hat_position = @(l)
		m = hat_pattern.search(text, l.from, l.count - 1
		m.size() > 0 ? m[0].from : l.from + l.count - 1
	hat_at_text = @(p) view.position__(hat_position(text.line_at_text(p)), false
	hat_at_view_line = @(line) hat_at_text(view.row_at_line(line).text
	move_to_hat_at_text = @(p) move_to(hat_position(text.line_at_text(p
	move_to_hat_at_line = @(line) move_to(hat_position(text.line_at(line
	goto = @(default, f) forward_n(-1, text.lines() - 1, count > 0 ? count : default + 1, f
	skip_loop = @(f)
		p = q = view.position().text
		for n = count > 0 ? count : 1; q = f(q)
			n = n - 1
			n > 0 || break
		q && q != p && view.position__(q, q > p
	skip_forward = @(pattern) skip_loop(@(p)
		m = pattern.search(text, p, -1
		m.size() > 0 && m[0].from + m[0].count
	skip_backward = @(pattern) skip_loop(@(p)
		l = text.line_at_text(p).index
		for q = l > 0 ? text.line_at(l - 1).from : 0
			m = pattern.search(text, q, p - q
			m.size() > 0 || return
			q = m[0].from
			r = q + m[0].count
			r < p || break q
			q = r
	do(@
		start = @(word) "(?:" + word + ")(?:(?!\\n)\\s)*(?:\\n(?:(?!\\n)\\s)*)?"
		end = @(word) "\\s*(?:" + word + ")"
		word = "\\w+|[^\\s\\w]*"
		WORD = "\\S*"
		:skip_word_start = new_pattern(start(word
		:skip_word_end = new_pattern(end(word
		:skip_WORD_start = new_pattern(start(WORD
		:skip_WORD_end = new_pattern(end(WORD
		:skip_paragraph = new_pattern(".\\n(?=\\n)|(?:.|\\n)$"
	skip_backward_paragraph = @ skip_loop(@(p)
		p > 0 || return
		for l = text.line_at_text(p); l.count <= 1; l = text.line_at(l.index - 1; l.index > 0 || return 0
		while l.index > 0
			l = text.line_at(l.index - 1
			l.count > 1 || break
		return l.from
	word_pattern = new_pattern("\\w+"
	search_word = @(reverse)
		p = view.position().text
		l = text.line_at_text(p
		from = l.from
		to = from + l.count - 1
		while
			m = word_pattern.search(text, from, to - from
			m.size() > 0 || throw Throwable("word not found"
			from = m[0].from + m[0].count
			from > p || continue
			view.position__(m[0].from, false
			history_push(search_history, :search_pattern = "\\b" + text.slice(m[0].from, m[0].count) + "\\b"
			:search_reverse = reverse
			return search_next[$](false
	pair_pattern = new_pattern("[([{]|([}\\])])"
	pair_items = {
		"(": "[()]"
		")": "[()]"
		"[": "[[\\]]"
		"]": "[[\\]]"
		"{": "[{}]"
		"}": "[{}]"
	map_marks = @(f)
		map = {
		key = @(i) KeyMap(@ $finish(@ f[$](i
		for i = 0; i < 26; i = i + 1; map[0x61 + i] = key(i
		map
	map_motion = {
		control("H"): KeyMap(@ $finish(@ backward(view.position().text, 0, @(p) view.position__(p, false
		letter(" "): KeyMap(@ $finish(@ forward(view.position().text, text.size(), @(p) view.position__(p, true
		letter("#"): KeyMap(@ search_word[$](true
		letter("$"): KeyMap(@ $finish(@
			view.target__(-1
			count > 1 && forward_n(view.head().line, view.size().line - 1, count - 1, view.line__
		letter("%"): KeyMap(@
			if count <= 0
				p = view.position().text
				l = text.line_at_text(p
				m = pair_pattern.search(text, p, l.from + l.count - 1 - p
				m.size() > 0 || return $reset(
				p = m[0].from
				item = text.slice(p, m[0].count
				f = (@(search) for p = :p, depth = 1
					m = search(p
					m.size() > 0 || break $reset(
					p = m[0].from
					depth = depth + (text.slice(p, m[0].count) == item ? 1 : -1
					depth > 0 || break $finish(@ move_to(p
				)[$
				with(new_pattern(pair_items[item]), @(pattern)
					if m[1].count > 0
						with(nata.Search(text, pattern), @(search) f(@(p) p > 0 ? search_last(search, p - 1) : '(
					else
						f(@(p) p < text.size() ? pattern.search(text, p + 1, -1) : '(
			else if count <= 100
				n = text.lines(
				$finish(@ forward_n(-1, n - 1, (count * n + 99) / 100, move_to_hat_at_line
		letter("'"): KeyMap(null, null, map_marks(@(i)
			move_to_hat_at_text(buffer.position_at_mark(i) || throw Throwable("mark is not set"
			$linewise(
		letter("*"): KeyMap(@ search_word[$](false
		letter("+"): KeyMap(@ $finish(@ forward(
			view.head().line, view.size().line - 1, hat_at_view_line
		letter(","): KeyMap(@ find_next[$](true
		letter("-"): KeyMap(@ $finish(@ backward(
			view.head().line, 0, hat_at_view_line
		letter("/"): KeyMap(@ search[$](false
		letter("0"): KeyMap(@
			if count > 0
				:count = count * 10
			else
				$finish(@ view.position__(view.head().text, false
		letter("1"): KeyMap(@ :count = count * 10 + 1
		letter("2"): KeyMap(@ :count = count * 10 + 2
		letter("3"): KeyMap(@ :count = count * 10 + 3
		letter("4"): KeyMap(@ :count = count * 10 + 4
		letter("5"): KeyMap(@ :count = count * 10 + 5
		letter("6"): KeyMap(@ :count = count * 10 + 6
		letter("7"): KeyMap(@ :count = count * 10 + 7
		letter("8"): KeyMap(@ :count = count * 10 + 8
		letter("9"): KeyMap(@ :count = count * 10 + 9
		letter(";"): KeyMap(@ find_next[$](false
		letter("?"): KeyMap(@ search[$](true
		letter("B"): KeyMap(@ $finish(@ skip_backward(skip_WORD_start
		letter("E"): KeyMap(@ $finish(@ skip_forward(skip_WORD_end
		letter("F"): find(true
		letter("G"): KeyMap(@ $finish(@ goto(text.lines() - 1, move_to_hat_at_line
		letter("N"): KeyMap(@ search_next[$](true
		letter("W"): KeyMap(@ $finish(@ skip_forward(skip_WORD_start
		letter("^"): KeyMap(@ $finish(@ hat_at_text(view.head().text
		letter("`"): KeyMap(null, null, map_marks(@(i) move_to(
			buffer.position_at_mark(i) || throw Throwable("mark is not set"
		letter("b"): KeyMap(@ $finish(@ skip_backward(skip_word_start
		letter("e"): KeyMap(@ $finish(@ skip_forward(skip_word_end
		letter("f"): find(false
		letter("g"): KeyMap(null, null, {
			letter("g"): KeyMap(@ $finish(@ goto(0, move_to_hat_at_line
		letter("h"): KeyMap(@ $finish(@ backward(
			view.position().text
			view.head().text
			@(p) view.position__(p, false
		letter("j"): KeyMap(@ $finish(@ forward(view.head().line, view.size().line - 1, view.line__
		letter("k"): KeyMap(@ $finish(@ backward(view.head().line, 0, view.line__
		letter("l"): KeyMap(@ $finish(@ forward(
			view.position().text
			view.row_at_line(view.head().line + 1).text - 1
			@(p) view.position__(p, true
		letter("n"): KeyMap(@ search_next[$](false
		letter("w"): KeyMap(@ $finish(@ skip_forward(skip_word_start
		letter("{"): KeyMap(@ $finish(@ skip_backward_paragraph(
		letter("|"): KeyMap(@ $finish(@ view.target__(count > 0 ? count - 1 : 0
		letter("}"): KeyMap(@ $finish(@ skip_forward(skip_paragraph
	map_motion[control("J")] = map_motion[letter("j"
	map_motion[control("M")] = map_motion[letter("+"
	map_motion[control("N")] = map_motion[letter("j"
	map_motion[control("P")] = map_motion[letter("k"
	Mode = Object + @
		$echo = @(f) input.each(@(x) f(String.from_code(x
		$prepare = @
			if progress != ""
				status.replace(0, -1, progress
				::progress = ""
			else if message != ""
				status.replace(0, -1, message
			else
				status.replace(0, -1, "" + $name + " <" +
					buffer.undos.size() +
					(buffer.logs ? "?" + buffer.logs.size() : "") +
					(buffer.redos.size() > 0 ? "|" + buffer.redos.size() : "") +
					(buffer.modified() ? ">* " : "> ") +
					join($echo
			status.lines() > 1 && return
			space = strip.width() - strip.size().x
			n = view.range(
			p = " " + (n > 0 ? view.top() * 100 / n : 100) + "%"
			space = space - p.size(
			space < 0 && return
			position = view.position(
			line = text.line_at_text(position.text
			s = " " + (line.index + 1) + "," +
				(position.text - line.from + 1) + "-" +
				(position.x - view.head().x + 1
			s.size() > space && (s = ""
			while s.size() < space; s = " " + s
			status.replace(status.size(), -1, s + p
		rewind_builtin = @
			:map = mode.map
			:fallback = @(c)
				mode.unknown(c
				rewind(
			:partial = @
				action = map.get(
				action || return
				::pending = '(@
					:::pending = null
					action[mode](
					rewind(
				, @
		rewind_mapping = @
			:map = buffer.maps.(mode.name)
			n = 0
			commit = @
				::pending = null
				cs = [
				for ; n > 0; :n = n - 1; cs.unshift(input.pop(
				if action
					action[mode](
					rewind(
				else
					rewind_builtin(
				cs.each(push
			:fallback = @(c)
				rewind_builtin(
				mode(c
			:partial = @
				action = map.get(
				if action
					:n = 0
					:action = action
				else
					:n = n + 1
				::pending = '(commit, host.timeout(1000, commit
		rewind = rewind_mapping
		$rewind = @ rewind(
		$nomap = @(f)
			last = rewind
			:rewind = rewind_builtin
			try
				rewind(
				f(
			finally
				:rewind = last
				rewind(
		$reset = @
			::count = 0
			::input = [
		$linewise = @
		$finish = @(f)
			f[$](
			$reset(
		$commit = @(f) $finish(@
			f(
			:::last_input = input
		$unknown = @(c) $reset(
		$__call = @(c) try
			try
				map = :map[c]
			catch Throwable t
				pending || return fallback(c
				pending[1](
				input.pop(
				pending[0](
				return push(c
			if pending
				pending[1](
				:pending = null
			if map.more()
				:map = map
				partial(
			else
				action = map.get(
				action && action[$](
				rewind(
		catch Throwable t
			::message = t.__string(
			mode.reset(
			rewind(
		$save = @
			count = :count
			::count = 0
			input = :input
			::input = [
			map = :map
			fallback = :fallback
			partial = :partial
			pending = :pending
			rewind = :rewind
			mode = :mode
			@
				:::count = count
				:::input = input
				::map = map
				::fallback = fallback
				::partial = partial
				::pending = pending
				::rewind = rewind
				:::mode = mode
	map = @(for_, lhs, rhs, noremap = false)
		# TODO: detect recursing.
		action = @
			each_code(lhs, @(c) input.pop(
			each_code(rhs, push
		kma = KeyMapAction(
			(noremap ? "*" : " ") + rhs
			noremap ? @ Mode.nomap(action) : action
		for_(@(x) x.put(lhs, kma
	for_nvo = @(maps) @(f)
		f(maps.NORMAL
		f(maps.VISUAL
		f(maps.operator
	for_ip = @(maps) @(f)
		f(maps.INSERT
		f(maps.prompt
	command_map_pattern = new_pattern("^\\s*(<buffer>)?\\s*(\\S+)\\s+(.+)"
	command_map = @(for_, noremap) @(i)
		match = command_map_pattern.search(status, i, -1
		if match.size() > 0
			lhs = status.slice(match[2].from, match[2].count
			rhs = status.slice(match[3].from, match[3].count
			if match[1].count > 0
				map(for_(buffer.maps), lhs, rhs, noremap
			else
				map(for_(maps), lhs, rhs, noremap
				buffers.each(@(x) for_(x.maps)(@(x) x.merge(lhs
		else
			list = @(maps) join(@(push)
				modes = {
					maps.NORMAL: '(1 << 0, "n"
					maps.VISUAL: '(1 << 1, "v"
					maps.operator: '(1 << 2, "o"
					maps.INSERT: '(1 << 3, "i"
					maps.prompt: '(1 << 4, "p"
				lhs2a2ms = {
				f = @(map, mode) map.each(@(lhs, action)
					a2ms = try
						lhs2a2ms[lhs]
					catch Throwable t
						lhs2a2ms[lhs] = {
					a2ms[action] = mode + (try
						a2ms[action]
					catch Throwable t
						0
					)
				for_maps = for_(maps
				for_maps(@(x) f(x, modes[x][0]
				xs = [
				lhs2a2ms.each(@(lhs, a2ms) a2ms.each(@(a, ms) xs.push('(lhs, a, ms
				xs.sort(@(x, y) x[0] != y[0] ? x[0] < y[0] : x[2] < y[2]
				xs.each(@(x)
					ms = join(@(f) for_maps(@(y)
						m = modes[y]
						f((x[2] & m[0]) == 0 ? " " : m[1]
					push("\n " + ms + "\t" + x[0] + "\t" + x[1]
			::message = "maps <buffer>" + list(buffer.maps) + "\nmaps" + list(maps
	command_unmap_pattern = new_pattern("^\\s*(<buffer>)?\\s*(\\S+)"
	command_unmap = @(for_) @(i)
		match = command_unmap_pattern.search(status, i, -1
		match.size() > 0 || throw Throwable("invalid arguments"
		lhs = status.slice(match[2].from, match[2].count
		if match[1].count > 0
			for_(buffer.maps)(@(x) x.remove(lhs
		else
			for_(maps)(@(x) x.remove(lhs
			buffers.each(@(x) for_(x.maps)(@(x) x.merge(lhs
	expand = @(s)
		s.size() > 0 || return s
		c = s.code_at(0
		c == 0x23 || return (c == 0x25 ? buffer.path : s
		i = s.size() > 1 ? Integer(s.substring(1)) : 0
		i > 0 && return buffers[i - 1].path
		alternate && return alternate.path
		throw Throwable("no alternate file"
	command_edit_pattern = new_pattern("^\\s*(%|#\\d*|\\S*)"
	command_write_pattern = new_pattern("^\\s*(%|#\\d*|\\S*)?"
	command_marks_pattern = new_pattern("^\\s*(:?([a-z](-[a-z])?)|\\S+)"
	command_marks_each = @(i, none, f)
		match = command_marks_pattern.search(status, i, -1
		match.size() > 0 || return none(
		while
			m1 = match[1
			m1.count > 0 || throw Throwable("invalid argument"
			i0 = status.slice(m1.from, 1).code_at(0) - 0x61
			i1 = m1.count < 3 ? i0 : status.slice(m1.from + 2, 1).code_at(0) - 0x61
			i0 > i1 && throw Throwable("invalid range"
			for ;; i0 = i0 + 1
				f(i0
				i0 < i1 || break
			match = command_marks_pattern.search(status, m1.from + m1.count, -1
			match.size() > 0 || break
	quit = @
		n = buffers.size(
		n > 1 || return host.quit(
		for i = 0; i < n; i = i + 1; buffers[i] === buffer && break
		switch_buffer(buffers[i > 0 ? i - 1 : i + 1
		remove_buffer(i
	builtin_commands = {
		"buffers": @(i) :message = "buffers" + join(@(f)
			n = buffers.size(
			for i = 0; i < n; i = i + 1
				x = buffers[i
				f("\n" + (i + 1) + (x === buffer ? " %" : x === alternate ? " #" : "  ") + (x.path ? " \"" + x.path + "\"" : " no name"
		"delmarks": @(i) command_marks_each(i
			@ throw Throwable("marks must be specified"
			@(i) buffer.mark_at_position(i, null
		"delmarks!": @(i) for i = 0; i < 26; i = i + 1; buffer.mark_at_position(i, null
		"edit": @(i)
			match = command_edit_pattern.search(status, i, -1
			m1 = match[1
			m1.count > 0 && open_buffer(expand(status.slice(m1.from, m1.count
		"file": @(i)
			n = view.range(
			:message = "\"" + buffer.path + "\" " + (buffer.modified() ? "[modified] " : "") + text.lines() + " lines --" + (n > 0 ? view.top() * 100 / n : 100) + "%--"
		"map": command_map(for_nvo, false
		"map!": command_map(for_ip, false
		"marks": @(i) :message = "marks" + join(@(f)
			g = @(i)
				p = buffer.position_at_mark(i
				p || return
				l = text.line_at_text(p
				f("\n " + String.from_code(0x61 + i) + " " + (l.index + 1) + " " + (p - l.from + 1
			command_marks_each(i
				@ for i = 0; i < 26; i = i + 1; g(i
				g
		"noremap": command_map(for_nvo, true
		"noremap!": command_map(for_ip, true
		"quit": @(i) buffer.modified() ? throw Throwable("not saved") : quit(
		"quit!": @(i) quit(
		"unmap": command_unmap(for_nvo
		"unmap!": command_unmap(for_ip
		"write": @(i)
			match = command_write_pattern.search(status, i, -1
			m1 = match[1
			path = m1.count > 0 ? expand(status.slice(m1.from, m1.count)) : buffer.path
			#path == buffer.path || host.exists(path) && throw Throwable("already exists"
			path == buffer.path || throw Throwable("writing to the other file is not supported yet"
			host.write(buffer.text, path
			buffer.mark_saved(
	builtin_commands["files"] = builtin_commands["buffers"
	builtin_commands["ls"] = builtin_commands["buffers"
	builtin_commands["delm"] = builtin_commands["delmarks"
	builtin_commands["delm!"] = builtin_commands["delmarks!"
	builtin_commands["e"] = builtin_commands["edit"
	builtin_commands["f"] = builtin_commands["file"
	builtin_commands["no"] = builtin_commands["noremap"
	builtin_commands["no!"] = builtin_commands["noremap!"
	builtin_commands["q"] = builtin_commands["quit"
	builtin_commands["q!"] = builtin_commands["quit!"
	builtin_commands["unm"] = builtin_commands["unmap"
	builtin_commands["unm!"] = builtin_commands["unmap!"
	builtin_commands["w"] = builtin_commands["write"
	commands = {
	push = @(c)
		input.push(c
		mode(c
	repeat_once = @(start)
		cs = [
		while input.size() > start; cs.unshift(input.pop(
		cs.each(push
	repeat = @(n, start) Mode.nomap(@ for ; n > 1; :n = n - 1; repeat_once(start
	insert = @
		start = input.size(
		:mode = ModeInsert(@
			c = input.pop(
			repeat(count, start
			input.push(c
	new_line = @(p)
		begin(view.position().text
		buffer.replace(p, 0, "\n"
		view.position__(p, false
		start = input.size(
		:mode = ModeInsert(@
			c = input.pop(
			Mode.nomap(@ for n = count; n > 1; n = n - 1
				buffer.replace(view.position().text, 0, "\n"
				repeat_once(start
			input.push(c
	register = '(false, ""
	yank = @(p, q, line = false) mode.finish(@ ::register = '(line, text.slice(p, q - p
	delete_and_edit = @(p, q, line) :register = '(line, buffer.replace(p, q - p, ""
	replace = @(p, q, line = false)
		delete_and_edit(p, q, line
		:mode = ModeInsert(@
	delete = @(p, q, line = false) mode.commit(@
		if p < q
			delete_and_edit(p, q, line
			commit(
		else
			buffer.cancel(
	literal = do(@
		add = @(base, i) @ ::code = code * base + i
		digit = @(map, depth, code) @
			::depth = depth
			::code = code
			map
		@(commit)
			Digit = Object + @
				$map
				$__initialize = @(f)
					$map = {
					f(@(base, c, i, n) for ; i < n; i = i + 1; :$map[c + i] = add(base, i
				$__get_at = @(c)
					$map[c](
					:::depth = depth - 1
					$
				$get = @ @ commit[$](code
				$more = @ depth > 0
			decimal = Digit(@(put) put(10, 0x30, 0, 10
			octal = Digit(@(put) put(8, 0x30, 0, 8
			hexadecimal = Digit(@(put)
				put(16, 0x30, 0, 10
				put(16, 0x37, 10, 16
				put(16, 0x57, 10, 16
			map = {
				letter("O"): digit(octal, 3, 0
				letter("X"): digit(hexadecimal, 2, 0
				letter("o"): digit(octal, 3, 0
				letter("x"): digit(hexadecimal, 2, 0
			for i = 0; i < 10; i = i + 1; map[0x30 + i] = digit(decimal, 2, i
			map_commit = KeyMap(@ commit[$](code
			do(Object + @
				$__get_at = @(c) try
					map[c](
				catch Throwable t
					:::code = c
					map_commit
				$get = @
				$more = @ true
	line_at_head = @ text.line_at_text(view.head().text).index
	view_line_at_y = @(y) view.row_at_y(y).line
	head_at_y = @(y) view.row_at_line(view_line_at_y(y
	top__ = @(row) view.into_view(row.y, view.height(
	scroll = @ count > 0 ? count : (view.height() + 1) / 2
	pages = @() (count > 0 ? count : 1) * (view.height() - 2
	scroll_to_top = @(f)
		goto(line_at_head(), f
		top__(view.head(
	top__offset = @(y, n) top__(head_at_y(y > n ? y - n : 0
	scroll_to_center = @(f)
		goto(line_at_head(), f
		top__offset(view.head().y, (view.height() - 1) / 2
	scroll_to_bottom = @(f)
		goto(line_at_head(), f
		top__offset(view.row_at_line(view.head().line + 1).y, view.height(
	map_motion_scroll = KeyMap(null, map_motion, {
		control("B"): KeyMap(@ $finish(@ backward_n(view.top(), 0, pages(), @(x)
			top = head_at_y(x
			hat_at_view_line(min(view_line_at_y(top.y + view.height() - 1), view.size().line - 1
			top__(top
		control("D"): KeyMap(@ $finish(@
			n = scroll(
			forward_n(view.head().y, view.range(), n, @(x)
				hat_at_view_line(view_line_at_y(x
				forward_n(view.top(), view.size().y - view.height(), n, @(x) top__(head_at_y(x
		control("E"): KeyMap(@ $finish(@ forward(view_line_at_y(view.top()), view.size().line - 1, @(x)
			top = view.row_at_line(x
			view.head().y < top.y && view.line__(top.line
			top__(top
		control("F"): KeyMap(@ $finish(@ forward_n(view.top(), view.range(), pages(), @(x)
			top = head_at_y(x
			hat_at_text(top.text
			top__(top
		control("U"): KeyMap(@ $finish(@
			n = scroll(
			backward_n(view.head().y, 0, n, @(x)
				hat_at_view_line(view_line_at_y(x
				backward_n(view.top(), 0, n, @(x) top__(head_at_y(x
		control("Y"): KeyMap(@ $finish(@ backward(view_line_at_y(view.top()), 0, @(x)
			top = view.row_at_line(x
			bottom = top.y + view.height(
			last = view.row_at_y(bottom - 1).line
			head = view.head(
			if head.line > last
				view.line__(last
				head = view.head(
			head.line > top.line && view.row_at(head.index + 1).y > bottom && view.line__(head.line - 1
			top__(top
		letter("z"): KeyMap(null, null, {
			control("M"): KeyMap(@ $finish(@ scroll_to_top(move_to_hat_at_line
			letter("-"): KeyMap(@ $finish(@ scroll_to_bottom(move_to_hat_at_line
			letter("."): KeyMap(@ $finish(@ scroll_to_center(move_to_hat_at_line
			letter("b"): KeyMap(@ $finish(@ scroll_to_bottom(move_to_line
			letter("c"): KeyMap(@ $finish(@ view.position__(view.folded(view.position().text, true), false
			letter("o"): KeyMap(@ $finish(@ view.folded(view.position().text, false
			letter("t"): KeyMap(@ $finish(@ scroll_to_top(move_to_line
			letter("z"): KeyMap(@ $finish(@ scroll_to_center(move_to_line
	mode = mode_normal = do(Mode + @
		command_pattern = new_pattern("^(\\w|!)+"
		command_history = [
		whitespace_pattern = new_pattern("\\s"
		$map = KeyMap(null, map_motion_scroll, {
			control("R"): KeyMap(@ $finish(@ times(@ buffer.redo(
			control("^"): KeyMap(@ $finish(@ switch_buffer(count > 0 ? buffers[count - 1] : alternate || throw Throwable("no alternate file"
			letter("."): KeyMap(@ Mode.nomap(@
				input.pop(
				last = last_input
				c = last.shift(
				if count > 0; while c >= 0x30 && c <= 0x39; c = last.shift(
				for ;; c = last.shift()
					push(c
					last.size() > 0 || break
			letter(":"): KeyMap(@ show_prompt(":", command_history
				@
				bind($, @(ok) !ok ? $reset() : $finish(@
					match = command_pattern.search(status, 1, -1
					match.size() > 0 || throw Throwable("invalid command"
					m = match[0]
					name = status.slice(m.from, m.count
					if buffer.commands.has(name)
						command = buffer.commands[name]
					else if commands.has(name)
						command = commands[name]
					else if builtin_commands.has(name)
						command = builtin_commands[name]
					else
						throw Throwable("no command: " + name
					command[$](m.from + m.count
			letter("A"): KeyMap(@
				view.target__(-1
				insert(
			letter("I"): KeyMap(@
				hat_at_text(view.head().text
				insert(
			letter("J"): KeyMap(@ $commit(@
				head = view.head(
				i = head.line + 1
				for n = count < 2 ? 2 : count; n > 1; n = n - 1
					i < text.lines() || break
					l = text.line_at(i
					p = l.from - 1
					view.position__(p, true
					q = hat_position(l
					buffer.logs || begin(p
					buffer.merge(p, q - p, p <= head.text || q >= l.from + l.count - 1 || text.slice(q, 1) == ")" || whitespace_pattern.search(text, p - 1, 1).size() > 0 ? "" : " "
				commit(
			letter("O"): KeyMap(@ new_line(view.head().text
			letter("Z"): KeyMap(null, null, {
				letter("Z"): KeyMap(@ $finish(@
					buffer.modified() && host.write(buffer.text, path
					quit(
			letter("a"): KeyMap(@
				view.position__(view.position().text + 1, true
				insert(
			letter("c"): KeyMap(@ ::mode = ModeOperator(begin, replace, {
				letter("c"): KeyMap(@ $for_lines(@(p, q)
					begin(p
					replace(p, q - 1, true
			letter("d"): KeyMap(@ ::mode = ModeOperator(begin, delete, {
				letter("d"): KeyMap(@ $for_lines(@(p, q)
					begin(p
					delete(p, q, true
			letter("i"): KeyMap(insert
			letter("m"): KeyMap(null, null, map_marks(@(i) buffer.mark_at_position(i, view.position().text
			letter("o"): KeyMap(@ new_line(text.line_at(view.head().line + 1).from
			letter("p"): KeyMap(@ $commit(@
				p = view.position().text
				begin(p
				register[0] && (p = text.line_at_text(p).from
				times(@ buffer.merge(p, 0, register[1]
				commit(
			letter("u"): KeyMap(@ $finish(@ times(@ buffer.undo(
			letter("v"): KeyMap(@
				::count = 0
				::input = [
				::mode = mode_visual
				mode.base = view.position().text
			letter("y"): KeyMap(@ ::mode = ModeOperator(@(p) view.position__(p, false), yank, {
				letter("y"): KeyMap(@ $for_lines(@(p, q) yank(p, q, true
		$name = 'NORMAL
	mode_visual = do(Mode + @
		clear = @
			xs = [
			with(host.overlay_iterator(selection), @(i)
				while x = i.next()
					x.value && xs.push('(x.from, x.count
			xs.each(@(x) selection.paint(x[0], x[1], false
			xs
		for_selection = @(c, f)
			xs = clear(
			x = xs.size() > 0 ? xs[0] : '(0, 0
			::input = [
			each_code("v" + x[1] + " " + c, input.push
			::count = 0
			f(x[0], x[0] + x[1]
		$map = KeyMap(null, map_motion_scroll, {
			control("["): KeyMap(@
				clear(
				::mode = mode_normal
				mode.reset(
			letter("c"): KeyMap(@ for_selection("c", @(p, q)
				begin(:$base
				replace(p, q
			letter("d"): KeyMap(@ for_selection("d", @(p, q)
				begin(:$base
				:::mode = mode_normal
				delete(p, q
			letter("y"): KeyMap(@ for_selection("y", @(p, q)
				view.position__(:$base, false
				:::mode = mode_normal
				yank(p, q
		$name = 'VISUAL
		$base
		$reset = @
			clear(
			position = view.position().text
			if position < $base
				selection.paint(position, $base - position, true
			else
				selection.paint($base, position - $base, true
			::count = 0
			::input = [
	ModeOperator = Mode + @
		$for_lines = @(f)
			$post = $reset
			l0 = text.line_at(view.head().line
			l = l0.index + (count > 0 ? count : $count > 0 ? $count : 1) - 1
			l >= text.lines() && (l = text.lines() - 1)
			l1 = l > l0.index ? text.line_at(l) : l0
			f(l0.from, l1.from + l1.count
		$map
		$name = 'operator
		$count
		$line
		$post
		$__initialize = @(begin, f, map)
			Mode.__initialize[$](
			$count = count
			::count = 0
			start = input.size(
			p0 = view.position().text
			$post = bind($, @
				:::count = 0
				$post = @ ::::count = 0
				repeat($count, start
				$post = $reset
				p1 = view.position().text
				begin(p0
				if p1 < p0
					p = p0
					:p0 = p1
					p1 = p
				if $line
					:p0 = text.line_at_text(p0).from
					l1 = text.line_at_text(p1
					p1 = l1.from + l1.count
				f(p0, p1, $line
			$map = KeyMap(null, map_motion, map
		$prepare = mode_normal.prepare
		$reset = @
			::mode = mode_normal
			mode.reset(
		$linewise = @ $line = true
		$finish = @(f)
			f[$](
			$post(
	ModeInsert = Mode + @
		backspace = KeyMap(@
			p = view.position().text
			if p > 0
				view.expose(p - 1
				buffer.logs || begin(p
				buffer.merge(p - 1, 1, ""
			$from = input.size(
		$map = KeyMap(null, {
			control("H"): backspace
			control("V"): literal(@(c) $unknown(c
			control("["): KeyMap(@
				$committing(
				::mode = mode_normal
				mode.commit(commit
			host.KEY_BACKSPACE: backspace
		$name = 'INSERT
		$committing
		$from
		$__initialize = @(committing)
			$committing = committing
			$from = input.size(
		$echo = @(f)
			n = input.size(
			for i = $from; i < n; i = i + 1; f(String.from_code(input[i
		$unknown = @(c)
			(c == host.KEY_ENTER || c == 0xd) && (c = 0xa
			p = view.position().text
			buffer.logs || begin(p
			buffer.merge(p, 0, String.from_code(c
			$from = input.size(
	ModePrompt = Mode + @
		done = @(ok)
			if ok
				each_code(status.slice($prompt.size(), -1), $input.push
				$input.push(0xd
			::input = $input
			$done(ok
		backspace = KeyMap(@
			n = status.size(
			n > $prompt.size() || return done[$](false
			$at = $history.size(
			$last = null
			status.replace(n - 1, 1, ""
			$doing(
		commit = KeyMap(@
			n = $prompt.size(
			status.size() > n && history_push($history, status.slice(n, -1
			done[$](true
		$map = KeyMap(null, {
			control("F"): KeyMap(@
				history_buffer && throw Throwable("invalid for command line"
				restore = Mode.save(
				i = buffers.size(
				::history_buffer = add_buffer(null, $prompt.code_at(0
				reject = @ :::message = "invalid for command line. :q to close."
				normal = history_buffer.maps.NORMAL.map
				normal[control("^")] = KeyMap(@ $finish(reject
				text = history_buffer.text
				close = @
					l = text.line_at_text(view.head().text
					switch_buffer(alternate
					status.replace(0, -1, $prompt + text.slice(l.from, l.count - 1
					remove_buffer(i
					restore(
				normal[control("C")] = KeyMap(rebind($, @
					close[$](
					::::current = strip
					$doing(
				commit = KeyMap(rebind($, @
					close[$](
					n = $prompt.size(
					status.size() > n && history_push($history, status.slice(n, -1
					$doing(
					done[$](true
				normal[control("M")] = commit
				normal[host.KEY_ENTER] = commit
				history_buffer.commands["edit"] = @(i) reject(
				history_buffer.commands["e"] = history_buffer.commands["edit"
				$history.each(@(x) text.replace(text.size(), 0, x + "\n"
				text.replace(text.size(), 0, status.slice($prompt.size(), -1
				::mode = mode_normal
				switch_buffer(history_buffer
				mode.reset(
				::message = "press enter to commit. :q to close."
			control("H"): backspace
			control("M"): commit
			control("N"): KeyMap(@ if $at < $history.size()
				$at = $at + 1
				n = $prompt.size(
				if $at < $history.size()
					status.replace(n, -1, $history[$at
				else
					status.replace(n, -1, $last
					$last = null
				$doing(
			control("P"): KeyMap(@ if $at > 0
				n = $prompt.size(
				$at < $history.size() || ($last = status.slice(n, -1
				$at = $at - 1
				status.replace(n, -1, $history[$at
				$doing(
			control("V"): literal(@(c) $unknown(c
			control("["): KeyMap(@
				status.replace($prompt.size(), -1, ""
				$doing(
				done[$](false
			host.KEY_BACKSPACE: backspace
			host.KEY_ENTER: commit
		$name = 'prompt
		$prompt
		$history
		$at
		$last
		$doing
		$done
		$input
		$__initialize = @(prompt, history, doing, done)
			status.replace(0, -1, prompt
			$prompt = prompt
			$history = history
			$at = history.size(
			$doing = doing
			$done = done
			$input = input
			::input = [
			::current = strip
		$prepare = @
		$unknown = @(c)
			$at = $history.size(
			$last = null
			status.replace(status.size(), 0, String.from_code(c
			$doing(
	(@(for_n)
		map(for_n, "\a", ":file\r", true
		map(for_n, "C", "c$", true
		map(for_n, "D", "d$", true
		map(for_n, "S", "cc", true
		map(for_n, "X", "d\b", true
		map(for_n, "s", "c ", true
		map(for_n, "x", "d ", true
	)(@(f) f(mode_normal.map
	(@(for_v)
		map(for_v, "s", "c", true
		map(for_v, "x", "d", true
	)(@(f) f(mode_visual.map
	switch_buffer(add_buffer(path
	do(Object + @
		$prepare = @ mode.prepare(
		$current = @ current
		$__call = @(c)
			::message = ""
			push(c
		$message = @(x) ::message = x
		$progress = @(x) ::progress = x
		$buffers = buffers
		$buffer = @ buffer
		$add_buffer = add_buffer
		$switch_buffer = switch_buffer
		$open_buffer = open_buffer
		$map = map
		$nomap = Mode.nomap
		$map_action = @(for_, lhs, name, action)
			kma = KeyMapAction("&" + name, @
				each_code(lhs, @(c) input.pop(
				action[$](
			for_(@(x) x.put(lhs, kma
		$commands = commands
