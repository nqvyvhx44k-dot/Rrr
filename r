<!DOCTYPE html>
<html lang="zh-Hant">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>肌肉學跑台模擬測驗系統</title>
  <script src="https://cdn.tailwindcss.com"></script>
  <script src="https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/pdf.min.js"></script>
  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=Noto+Sans+TC:wght@400;500;700;900&display=swap" rel="stylesheet" />
  <script>
    tailwind.config = {
      theme: {
        extend: {
          fontFamily: {
            sans: ['"Noto Sans TC"', 'Inter', 'system-ui', 'sans-serif'],
            display: ['Inter', '"Noto Sans TC"', 'system-ui', 'sans-serif']
          }
        }
      }
    };
  </script>
  <style>
    body {
      font-family: 'Noto Sans TC', 'Inter', system-ui, sans-serif;
      background-color: #f8fafc;
      color: #0f172a;
      -webkit-font-smoothing: antialiased;
    }
    .tabular-timer {
      font-variant-numeric: tabular-nums;
      font-family: 'Inter', monospace;
    }
    ::-webkit-scrollbar {
      width: 6px;
      height: 6px;
    }
    ::-webkit-scrollbar-track {
      background: #f1f5f9;
      border-radius: 9999px;
    }
    ::-webkit-scrollbar-thumb {
      background: #cbd5e1;
      border-radius: 9999px;
    }
  </style>
</head>
<body class="min-h-screen flex flex-col bg-slate-50 text-slate-800">

  <!-- Top Header -->
  <header class="bg-white border-b border-slate-200 sticky top-0 z-30">
    <div class="max-w-6xl mx-auto px-4 sm:px-6 h-16 flex items-center justify-between gap-3">
      <div class="flex items-center gap-3 min-w-0">
        <div class="w-9 h-9 rounded-xl bg-teal-700 text-white flex items-center justify-center shrink-0 shadow-xs">
          <svg class="w-5 h-5" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2" />
          </svg>
        </div>
        <div class="truncate">
          <h1 class="text-base sm:text-lg font-bold text-slate-900 truncate">肌肉學跑台模擬測驗</h1>
          <p class="text-xs text-slate-500 hidden sm:block">雅凌（3:00 抽2題・不可換）｜詩辰（3:00 抽1題・可換1次）</p>
        </div>
      </div>

      <div class="flex items-center gap-2 shrink-0">
        <button
          type="button"
          onclick="navigateTo('cover')"
          class="px-3.5 py-2 rounded-xl text-sm font-medium bg-slate-100 hover:bg-slate-200 text-slate-700 transition cursor-pointer"
        >
          返回封面
        </button>
        <button
          type="button"
          onclick="toggleRuleModal(true)"
          class="px-3.5 py-2 rounded-xl text-sm font-medium border border-slate-200 hover:bg-slate-50 text-slate-600 transition cursor-pointer"
        >
          規則說明
        </button>
      </div>
    </div>
  </header>

  <!-- Toast Banner -->
  <div id="toastContainer" class="fixed top-20 right-4 left-4 sm:left-auto sm:w-96 z-50 flex flex-col gap-2 pointer-events-none"></div>

  <!-- Main Content -->
  <main class="flex-1 max-w-6xl w-full mx-auto px-4 sm:px-6 py-6 sm:py-8">

    <!-- ==================== VIEW 1: COVER ==================== -->
    <section id="coverView" class="space-y-6">
      <!-- Upload Box -->
      <div class="bg-white rounded-2xl border border-slate-200 shadow-xs p-5 sm:p-7">
        <div class="flex flex-col md:flex-row md:items-center md:justify-between gap-4 pb-5 border-b border-slate-100">
          <div>
            <h2 class="text-xl font-bold text-slate-900">1. 上傳肌肉講義 PDF</h2>
            <p class="text-sm text-slate-500 mt-1">
              可一次多選上傳。系統依檔名自動分類至「雅凌」或「詩辰」，合併跨頁表格並排除「不考」肌肉。
            </p>
          </div>

          <div class="flex flex-wrap items-center gap-2.5">
            <label
              for="pdfFileInput"
              class="inline-flex items-center justify-center gap-2 px-4 py-2.5 rounded-xl bg-teal-700 hover:bg-teal-800 text-white text-sm font-semibold shadow-xs transition cursor-pointer"
            >
              <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2.2" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" d="M4 16v1a3 3 0 003 3h10a3 3 0 003-3v-1m-4-8l-4-4m0 0L8 8m4-4v12" />
              </svg>
              選擇 PDF 檔案
            </label>
            <input
              id="pdfFileInput"
              type="file"
              accept=".pdf,application/pdf"
              multiple
              class="hidden"
              onchange="handleFilesSelected(event)"
            />

            <button
              id="clearAllFilesBtn"
              type="button"
              onclick="clearAllFiles()"
              disabled
              class="px-3.5 py-2.5 rounded-xl text-sm font-medium border border-slate-200 text-slate-600 hover:bg-slate-50 transition cursor-pointer disabled:opacity-40 disabled:pointer-events-none"
            >
              清除全部
            </button>
          </div>
        </div>

        <!-- Drag & Drop Zone -->
        <div
          id="dropZone"
          class="mt-5 border-2 border-dashed border-slate-200 hover:border-teal-500 rounded-2xl p-6 text-center transition bg-slate-50/60"
        >
          <p class="text-sm font-medium text-slate-700">
            將 PDF 檔案拖曳至此處，或點擊上方「選擇 PDF 檔案」
          </p>
          <p class="text-xs text-slate-400 mt-1">
            檔名含「雅凌」自動分入左列；含「詩辰」自動分入右列；未標示老師名稱亦可手動指定。
          </p>
        </div>

        <!-- Progress Bar -->
        <div id="parseProgressBox" class="hidden mt-5 bg-slate-50 border border-slate-200 rounded-xl p-4">
          <div class="flex items-center justify-between text-xs font-medium text-slate-700 mb-2">
            <span id="parseStatusText">正在解析 PDF 表格與圖片...</span>
            <span id="parsePercentText">0%</span>
          </div>
          <div class="w-full h-2.5 bg-slate-200 rounded-full overflow-hidden">
            <div id="parseProgressBar" class="h-full bg-teal-700 transition-all duration-200 w-0"></div>
          </div>
        </div>

        <!-- Unassigned Filenames -->
        <div id="unassignedBox" class="hidden mt-5 bg-amber-50/80 border border-amber-200 rounded-xl p-4">
          <div class="text-sm font-semibold text-amber-900 mb-2">
            以下檔案名稱未包含「雅凌」或「詩辰」，請選擇歸屬老師：
          </div>
          <div id="unassignedList" class="space-y-2"></div>
        </div>
      </div>

      <!-- Two Columns: Left = 雅凌, Right = 詩辰 -->
      <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
        <!-- Left Column: 雅凌 -->
        <div class="bg-white rounded-2xl border border-slate-200 shadow-xs overflow-hidden flex flex-col">
          <div class="px-5 py-4 bg-teal-50 border-b border-teal-100 flex items-center justify-between">
            <div>
              <div class="flex items-center gap-2">
                <span class="w-2.5 h-2.5 rounded-full bg-teal-700"></span>
                <h3 class="text-lg font-bold text-teal-900">雅凌老師範圍</h3>
              </div>
              <p class="text-xs text-teal-800/80 mt-0.5">計時 03:00・上下同時抽 2 條肌肉・不可換肌肉</p>
            </div>
            <span id="yalingPoolBadge" class="px-3 py-1 rounded-full text-xs font-semibold bg-white text-teal-800 border border-teal-200">
              已選 0 題
            </span>
          </div>

          <div class="p-5 flex-1">
            <div id="yalingFileList" class="space-y-2.5">
              <div class="text-sm text-slate-400 text-center py-8 border border-dashed border-slate-100 rounded-xl">
                尚未上傳雅凌老師的檔案
              </div>
            </div>
          </div>
        </div>

        <!-- Right Column: 詩辰 -->
        <div class="bg-white rounded-2xl border border-slate-200 shadow-xs overflow-hidden flex flex-col">
          <div class="px-5 py-4 bg-indigo-50 border-b border-indigo-100 flex items-center justify-between">
            <div>
              <div class="flex items-center gap-2">
                <span class="w-2.5 h-2.5 rounded-full bg-indigo-700"></span>
                <h3 class="text-lg font-bold text-indigo-900">詩辰老師範圍</h3>
              </div>
              <p class="text-xs text-indigo-800/80 mt-0.5">計時 03:00・抽取 1 條肌肉・可換肌肉 1 次</p>
            </div>
            <span id="shichenPoolBadge" class="px-3 py-1 rounded-full text-xs font-semibold bg-white text-indigo-800 border border-indigo-200">
              已選 0 題
            </span>
          </div>

          <div class="p-5 flex-1">
            <div id="shichenFileList" class="space-y-2.5">
              <div class="text-sm text-slate-400 text-center py-8 border border-dashed border-slate-100 rounded-xl">
                尚未上傳詩辰老師的檔案
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Start Action Footer -->
      <div class="bg-white rounded-2xl border border-slate-200 shadow-xs p-5 flex flex-col sm:flex-row items-center justify-between gap-4">
        <div class="text-center sm:text-left">
          <p id="selectionSummaryText" class="text-sm font-semibold text-slate-800">
            請先上傳 PDF 並勾選單一老師的範圍
          </p>
          <p id="selectionDetailText" class="text-xs text-slate-500 mt-0.5">
            每次測驗僅能勾選其中一位老師的範圍，勾選另一位會自動取消前一位的勾選。
          </p>
        </div>

        <button
          id="startExamBtn"
          type="button"
          onclick="startExamSession()"
          disabled
          class="w-full sm:w-auto px-7 py-3.5 rounded-xl bg-teal-700 hover:bg-teal-800 text-white font-bold text-base shadow-xs transition cursor-pointer disabled:bg-slate-200 disabled:text-slate-400 disabled:cursor-not-allowed"
        >
          開始抽題作答
        </button>
      </div>
    </section>

    <!-- ==================== VIEW 2: QUIZ / COUNTDOWN ==================== -->
    <section id="quizView" class="hidden max-w-3xl mx-auto">
      <div class="bg-white rounded-3xl border border-slate-200 shadow-xs p-6 sm:p-10">
        <!-- Timer Header -->
        <div class="flex flex-col items-center text-center pb-6 border-b border-slate-100">
          <div id="quizTeacherPill" class="inline-flex items-center gap-2 px-3.5 py-1 rounded-full text-xs font-bold mb-3">
            <span>作答模式</span>
          </div>

          <div class="text-xs uppercase tracking-widest text-slate-400 font-semibold mb-1">剩餘作答時間</div>
          <div id="countdownDisplay" class="tabular-timer text-5xl sm:text-6xl font-extrabold text-slate-900 tracking-tight">
            03:00
          </div>
          <p id="quizRuleHint" class="text-xs text-slate-500 mt-2">
            作答期間僅顯示英文肌肉名稱，結束後顯示完整中文與原文解析
          </p>
        </div>

        <!-- English-Only Muscle Display -->
        <div id="quizMusclesContainer" class="my-8 space-y-4"></div>

        <!-- Bottom Action Buttons -->
        <div class="pt-4 border-t border-slate-100 flex flex-col sm:flex-row items-center justify-center gap-3.5">
          <button
            id="swapMuscleBtn"
            type="button"
            onclick="handleSwapMuscle()"
            class="hidden w-full sm:w-auto px-6 py-3.5 rounded-xl border-2 border-indigo-600 text-indigo-700 hover:bg-indigo-50 font-bold text-sm sm:text-base transition cursor-pointer disabled:opacity-40 disabled:border-slate-200 disabled:text-slate-400 disabled:cursor-not-allowed"
          >
            換肌肉（剩餘 1 次）
          </button>

          <button
            id="finishExamBtn"
            type="button"
            onclick="finishExamAndShowAnswer(false)"
            class="w-full sm:w-auto px-8 py-3.5 rounded-xl bg-slate-900 hover:bg-slate-800 text-white font-bold text-sm sm:text-base shadow-xs transition cursor-pointer"
          >
            結束作答
          </button>
        </div>
      </div>
    </section>

    <!-- ==================== VIEW 3: ANSWER & SUPPLEMENT ==================== -->
    <section id="answerView" class="hidden space-y-6">
      <div class="bg-white rounded-2xl border border-slate-200 shadow-xs p-5 sm:p-6 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <div class="flex items-center gap-2">
            <span id="answerStatusBadge" class="px-2.5 py-1 rounded-lg text-xs font-bold bg-emerald-50 text-emerald-700 border border-emerald-200">
              作答完成・原文解答
            </span>
            <span id="answerTeacherText" class="text-xs font-medium text-slate-500"></span>
          </div>
          <h2 class="text-xl sm:text-2xl font-bold text-slate-900 mt-2">肌肉原文解析與關聯補充</h2>
        </div>

        <div class="flex flex-wrap items-center gap-2.5">
          <button
            type="button"
            onclick="drawNextFromCurrentScope()"
            class="px-5 py-2.5 rounded-xl bg-teal-700 hover:bg-teal-800 text-white text-sm font-bold shadow-xs transition cursor-pointer"
          >
            再抽一題
          </button>
          <button
            type="button"
            onclick="navigateTo('cover')"
            class="px-4 py-2.5 rounded-xl border border-slate-200 hover:bg-slate-50 text-slate-700 text-sm font-semibold transition cursor-pointer"
          >
            返回封面
          </button>
        </div>
      </div>

      <!-- Primary Answer Cards -->
      <div id="primaryAnswersList" class="space-y-6"></div>

      <!-- Cross-Reference Palpation Supplement Cards -->
      <div id="supplementSection" class="hidden space-y-4">
        <div class="flex flex-wrap items-center gap-2 px-1">
          <span class="w-2.5 h-2.5 rounded-full bg-amber-500"></span>
          <h3 class="text-lg font-bold text-slate-900">補充資料（關聯肌肉原文）</h3>
          <span class="text-xs text-slate-500">偵測到觸診方法提及關聯肌肉，已自動擷取該肌肉原文與圖片</span>
        </div>
        <div id="supplementCardsList" class="space-y-5"></div>
      </div>
    </section>

  </main>

  <!-- Rule Modal -->
  <div id="ruleModal" class="hidden fixed inset-0 z-50 bg-slate-900/40 backdrop-blur-xs flex items-center justify-center p-4">
    <div class="bg-white rounded-2xl border border-slate-200 max-w-xl w-full max-h-[85vh] overflow-y-auto p-6 shadow-xl">
      <div class="flex items-center justify-between pb-3 border-b border-slate-100">
        <h3 class="text-lg font-bold text-slate-900">測驗規則說明</h3>
        <button type="button" onclick="toggleRuleModal(false)" class="p-1.5 rounded-lg text-slate-400 hover:text-slate-700 hover:bg-slate-100 cursor-pointer">
          ✕
        </button>
      </div>
      <div class="mt-4 space-y-3 text-sm text-slate-700 leading-relaxed">
        <p><strong>1. 上傳與分類：</strong>上傳 PDF 後依檔名自動歸類至左列「雅凌」或右列「詩辰」。每次測驗僅能勾選同一位老師的範圍；跨頁表格會自動合併，「不考」項目不會放入題庫。</p>
        <p><strong>2. 雅凌規則：</strong>計時 <strong>03:00</strong>，上下同時顯示 <strong>2 條肌肉的純英文名稱</strong>，<strong>不可換肌肉</strong>。</p>
        <p><strong>3. 詩辰規則：</strong>計時 <strong>03:00</strong>，顯示 <strong>1 條肌肉的純英文名稱</strong>，<strong>可按「換肌肉」1 次</strong>（不重置計時器）。</p>
        <p><strong>4. 解答與補充：</strong>作答期間僅顯示英文名稱，按「結束作答」或時間到後顯示中英文名稱、起點、止點、神經支配、動作、觸診原文與圖片；若觸診提到其他肌肉（如「與股直肌相同」），會自動附上該肌肉原文補充。</p>
      </div>
      <div class="mt-6 text-right">
        <button type="button" onclick="toggleRuleModal(false)" class="px-5 py-2 rounded-xl bg-teal-700 text-white text-sm font-semibold cursor-pointer">
          我知道了
        </button>
      </div>
    </div>
  </div>

  <!-- Image Lightbox -->
  <div id="imageLightbox" class="hidden fixed inset-0 z-50 bg-slate-950/80 flex items-center justify-center p-4" onclick="closeImageLightbox()">
    <div class="relative max-w-3xl w-full bg-white rounded-2xl p-3 shadow-2xl" onclick="event.stopPropagation()">
      <div class="flex items-center justify-between px-2 pb-2">
        <span id="lightboxCaption" class="text-xs font-medium text-slate-600">圖片預覽</span>
        <button type="button" onclick="closeImageLightbox()" class="px-2.5 py-1 rounded-lg text-xs font-semibold bg-slate-100 hover:bg-slate-200 text-slate-700 cursor-pointer">
          關閉
        </button>
      </div>
      <img id="lightboxImg" src="" alt="放大預覽" class="w-full max-h-[75vh] object-contain rounded-xl bg-slate-50" />
    </div>
  </div>

  <script>
    if (window.pdfjsLib) {
      pdfjsLib.GlobalWorkerOptions.workerSrc =
        'https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/pdf.worker.min.js';
    }

    const state = {
      uploadedFiles: [],
      activeTeacher: null, // 'yaling' | 'shichen' | null
      quiz: {
        teacher: null,
        muscles: [],
        remainingSeconds: 180,
        timerId: null,
        swapUsed: false,
        lastDrawnIds: new Set()
      }
    };

    // ==================== NOTIFICATIONS & MODALS ====================
    function showToast(message, type = 'info') {
      const container = document.getElementById('toastContainer');
      const toast = document.createElement('div');
      const colorMap = {
        info: 'bg-slate-900 text-white',
        success: 'bg-teal-700 text-white',
        warn: 'bg-amber-600 text-white',
        error: 'bg-rose-700 text-white'
      };
      toast.className = `pointer-events-auto px-4 py-3 rounded-xl text-sm font-medium shadow-lg transition-all duration-300 ${colorMap[type] || colorMap.info}`;
      toast.textContent = message;
      container.appendChild(toast);

      setTimeout(() => {
        toast.style.opacity = '0';
        toast.style.transform = 'translateY(-6px)';
        setTimeout(() => toast.remove(), 250);
      }, 3200);
    }

    function toggleRuleModal(show) {
      document.getElementById('ruleModal').classList.toggle('hidden', !show);
    }

    function openImageLightbox(src, caption = '圖片預覽') {
      const modal = document.getElementById('imageLightbox');
      document.getElementById('lightboxImg').src = src;
      document.getElementById('lightboxCaption').textContent = caption;
      modal.classList.remove('hidden');
    }

    function closeImageLightbox() {
      document.getElementById('imageLightbox').classList.add('hidden');
      document.getElementById('lightboxImg').src = '';
    }

    // ==================== NAVIGATION ====================
    function navigateTo(viewName) {
      if (viewName !== 'quiz') {
        stopCountdownTimer();
      }
      document.getElementById('coverView').classList.toggle('hidden', viewName !== 'cover');
      document.getElementById('quizView').classList.toggle('hidden', viewName !== 'quiz');
      document.getElementById('answerView').classList.toggle('hidden', viewName !== 'answer');

      if (viewName === 'cover') {
        renderCoverUI();
      }
      window.scrollTo({ top: 0, behavior: 'smooth' });
    }

    // ==================== FILE UPLOAD & DRAG/DROP ====================
    const dropZone = document.getElementById('dropZone');
    ['dragenter', 'dragover'].forEach((evt) => {
      dropZone.addEventListener(evt, (e) => {
        e.preventDefault();
        dropZone.classList.add('border-teal-600', 'bg-teal-50/40');
      });
    });
    ['dragleave', 'drop'].forEach((evt) => {
      dropZone.addEventListener(evt, (e) => {
        e.preventDefault();
        dropZone.classList.remove('border-teal-600', 'bg-teal-50/40');
      });
    });
    dropZone.addEventListener('drop', (e) => {
      const files = Array.from(e.dataTransfer?.files || []).filter(
        (f) => f.type === 'application/pdf' || f.name.toLowerCase().endsWith('.pdf')
      );
      if (files.length === 0) {
        showToast('請拖曳 PDF 格式檔案', 'warn');
        return;
      }
      processUploadedPdfFiles(files);
    });

    function handleFilesSelected(event) {
      const files = Array.from(event.target.files || []);
      event.target.value = '';
      if (files.length > 0) {
        processUploadedPdfFiles(files);
      }
    }

    function detectTeacherByFilename(fileName) {
      if (fileName.includes('雅凌')) return 'yaling';
      if (fileName.includes('詩辰')) return 'shichen';
      return 'unassigned';
    }

    async function processUploadedPdfFiles(files) {
      const progressBox = document.getElementById('parseProgressBox');
      const progressBar = document.getElementById('parseProgressBar');
      const statusText = document.getElementById('parseStatusText');
      const percentText = document.getElementById('parsePercentText');

      progressBox.classList.remove('hidden');
      let completedCount = 0;

      for (const file of files) {
        const pct = Math.round((completedCount / files.length) * 100);
        progressBar.style.width = `${pct}%`;
        percentText.textContent = `${pct}%`;
        statusText.textContent = `正在解析「${file.name}」...`;

        try {
          const parsedDoc = await parseSinglePdfFile(file, (subStatus) => {
            statusText.textContent = `「${file.name}」：${subStatus}`;
          });

          state.uploadedFiles = state.uploadedFiles.filter((f) => f.fileName !== file.name);
          state.uploadedFiles.push(parsedDoc);
          showToast(`已載入「${file.name}」（共 ${parsedDoc.muscles.length} 條肌肉）`, 'success');
        } catch (err) {
          console.error('PDF parse error:', err);
          showToast(`解析「${file.name}」時發生錯誤`, 'error');
        }

        completedCount++;
        const donePct = Math.round((completedCount / files.length) * 100);
        progressBar.style.width = `${donePct}%`;
        percentText.textContent = `${donePct}%`;
      }

      statusText.textContent = '全部檔案解析完成';
      setTimeout(() => {
        progressBox.classList.add('hidden');
      }, 900);

      renderCoverUI();
    }

    function clearAllFiles() {
      state.uploadedFiles = [];
      state.activeTeacher = null;
      state.quiz.lastDrawnIds.clear();
      renderCoverUI();
      showToast('已清除所有已上傳檔案', 'info');
    }

    // ==================== PDF PARSER, CROSS-PAGE MERGING & IMAGES ====================
    async function parseSinglePdfFile(file, onProgress) {
      const arrayBuffer = await file.arrayBuffer();
      const pdf = await pdfjsLib.getDocument({ data: arrayBuffer }).promise;
      const numPages = pdf.numPages;

      const pagesData = [];
      for (let p = 1; p <= numPages; p++) {
        onProgress?.(`讀取第 ${p} / ${numPages} 頁`);
        const page = await pdf.getPage(p);
        const textContent = await page.getTextContent();

        const viewport = page.getViewport({ scale: 1.35 });
        const canvas = document.createElement('canvas');
        canvas.width = Math.floor(viewport.width);
        canvas.height = Math.floor(viewport.height);
        const ctx = canvas.getContext('2d');
        await page.render({ canvasContext: ctx, viewport }).promise;
        const pageDataUrl = canvas.toDataURL('image/jpeg', 0.82);

        const extractedPageImages = await extractImagesFromPage(page, viewport);

        const items = textContent.items
          .filter((it) => it.str && it.str.trim().length > 0)
          .map((it) => {
            const tx = it.transform[4];
            const ty = it.transform[5];
            return {
              str: it.str,
              x: tx,
              y: ty
            };
          });

        pagesData.push({
          pageNum: p,
          width: viewport.width,
          height: viewport.height,
          items,
          pageDataUrl,
          images: extractedPageImages
        });
      }

      onProgress?.('合併跨頁表格與建立題庫...');
      const muscles = buildMusclesFromPages(pagesData, file.name);
      const teacher = detectTeacherByFilename(file.name);

      return {
        id: `file_${Date.now()}_${Math.random().toString(36).slice(2, 7)}`,
        fileName: file.name,
        teacher,
        checked: false,
        muscles
      };
    }

    // Track PDF transformation matrices to extract every image's exact page bounding box (x, y, width, height)
    async function extractImagesFromPage(page, viewport) {
      const images = [];
      try {
        const opList = await page.getOperatorList();
        const OPS = pdfjsLib.OPS;

        const multiplyMatrix = (m1, m2) => [
          m1[0] * m2[0] + m1[2] * m2[1],
          m1[1] * m2[0] + m1[3] * m2[1],
          m1[0] * m2[2] + m1[2] * m2[3],
          m1[1] * m2[2] + m1[3] * m2[3],
          m1[0] * m2[4] + m1[2] * m2[5] + m1[4],
          m1[1] * m2[4] + m1[3] * m2[5] + m1[5]
        ];

        let ctm = [1, 0, 0, 1, 0, 0];
        const ctmStack = [];
        const seenBBoxes = new Set();

        for (let i = 0; i < opList.fnArray.length; i++) {
          const fn = opList.fnArray[i];
          const args = opList.argsArray[i];

          if (fn === OPS.save) {
            ctmStack.push([...ctm]);
            continue;
          }
          if (fn === OPS.restore) {
            if (ctmStack.length > 0) ctm = ctmStack.pop();
            continue;
          }
          if (fn === OPS.transform && Array.isArray(args) && args.length >= 6) {
            ctm = multiplyMatrix(ctm, args);
            continue;
          }

          if (
            fn === OPS.paintImageXObject ||
            fn === OPS.paintInlineImageXObject ||
            fn === OPS.paintImageMaskXObject
          ) {
            const imgKey = args?.[0];
            if (!imgKey) continue;

            try {
              const imgObj = await new Promise((resolve) => {
                if (typeof imgKey === 'object' && imgKey.data) {
                  resolve(imgKey);
                } else if (page.objs.has(imgKey)) {
                  resolve(page.objs.get(imgKey));
                } else if (page.commonObjs && page.commonObjs.has(imgKey)) {
                  resolve(page.commonObjs.get(imgKey));
                } else {
                  page.objs.get(imgKey, (obj) => resolve(obj));
                }
              });

              if (imgObj && imgObj.width >= 28 && imgObj.height >= 28) {
                const imgCanvas = document.createElement('canvas');
                imgCanvas.width = imgObj.width;
                imgCanvas.height = imgObj.height;
                const imgCtx = imgCanvas.getContext('2d');

                if (imgObj.bitmap) {
                  imgCtx.drawImage(imgObj.bitmap, 0, 0);
                } else if (imgObj.data) {
                  const pixelCount = imgObj.width * imgObj.height;
                  const rgba = new Uint8ClampedArray(pixelCount * 4);

                  if (imgObj.data.length === pixelCount * 4) {
                    rgba.set(imgObj.data);
                  } else if (imgObj.data.length === pixelCount * 3) {
                    for (let pIdx = 0, rIdx = 0; pIdx < imgObj.data.length; pIdx += 3, rIdx += 4) {
                      rgba[rIdx] = imgObj.data[pIdx];
                      rgba[rIdx + 1] = imgObj.data[pIdx + 1];
                      rgba[rIdx + 2] = imgObj.data[pIdx + 2];
                      rgba[rIdx + 3] = 255;
                    }
                  } else {
                    const step = Math.max(1, Math.floor(imgObj.data.length / pixelCount));
                    for (let pIdx = 0, rIdx = 0; rIdx < rgba.length; rIdx += 4, pIdx += step) {
                      const val = imgObj.data[pIdx] ?? 200;
                      rgba[rIdx] = val;
                      rgba[rIdx + 1] = val;
                      rgba[rIdx + 2] = val;
                      rgba[rIdx + 3] = 255;
                    }
                  }

                  const imageData = new ImageData(rgba, imgObj.width, imgObj.height);
                  imgCtx.putImageData(imageData, 0, 0);
                }

                const dataUrl = imgCanvas.toDataURL('image/jpeg', 0.88);
                if (dataUrl && dataUrl.length > 400) {
                  // Unit square corners [0,0], [1,0], [0,1], [1,1] transformed by CTM give PDF user-space coordinates (matching textContent item.transform[4],[5])
                  const corners = [
                    [ctm[4], ctm[5]],
                    [ctm[0] + ctm[4], ctm[1] + ctm[5]],
                    [ctm[2] + ctm[4], ctm[3] + ctm[5]],
                    [ctm[0] + ctm[2] + ctm[4], ctm[1] + ctm[3] + ctm[5]]
                  ];
                  const xs = corners.map((c) => c[0]);
                  const ys = corners.map((c) => c[1]);
                  const minX = Math.min(...xs);
                  const maxX = Math.max(...xs);
                  const minY = Math.min(...ys);
                  const maxY = Math.max(...ys);
                  const boxW = maxX - minX;
                  const boxH = maxY - minY;

                  // Filter out tiny decorative icons/lines and full-page background scans
                  const pagePdfW = viewport ? viewport.viewBox[2] - viewport.viewBox[0] : 600;
                  const pagePdfH = viewport ? viewport.viewBox[3] - viewport.viewBox[1] : 850;
                  if (boxW >= 18 && boxH >= 18 && boxW < pagePdfW * 0.85 && boxH < pagePdfH * 0.85) {
                    const bboxKey = `${Math.round(minX)}_${Math.round(minY)}_${Math.round(boxW)}_${Math.round(boxH)}`;
                    if (!seenBBoxes.has(bboxKey)) {
                      seenBBoxes.add(bboxKey);
                      images.push({
                        src: dataUrl,
                        x: minX,
                        y: (minY + maxY) / 2,
                        minY,
                        maxY,
                        width: boxW,
                        height: boxH,
                        pixelWidth: imgObj.width,
                        pixelHeight: imgObj.height
                      });
                    }
                  }
                }
              }
            } catch (_) {}
          }
        }
      } catch (_) {}

      // Sort top-to-bottom (descending PDF Y), then left-to-right (ascending PDF X)
      images.sort((a, b) => {
        if (Math.abs(b.y - a.y) > 15) return b.y - a.y;
        return a.x - b.x;
      });
      return images;
    }

    function buildMusclesFromPages(pagesData, fileName) {
      const muscles = [];
      let currentMuscle = null;
      const colBounds = detectColumnBoundaries(pagesData);

      for (const page of pagesData) {
        const lines = groupItemsIntoLines(page.items);
        const filteredLines = lines.filter((line) => !isTableHeaderLine(line.text));

        // Track vertical Y-spans (topY to bottomY in PDF coordinates) for every muscle segment on this page
        const pageSegments = [];
        let activeSegment = currentMuscle
          ? {
              muscle: currentMuscle,
              topY: page.height,
              bottomY: 0,
              hasLines: false,
              isExcluded: false
            }
          : null;

        for (const line of filteredLines) {
          const cells = splitLineIntoColumns(line.items, colBounds);
          const col0 = cells.col0.trim();
          const restText = [cells.col1, cells.col2, cells.col3, cells.col4, cells.col5]
            .map((s) => s.trim())
            .filter(Boolean)
            .join(' ');

          // Skip "不考" rows completely and close previous segment's bottom boundary cleanly
          if (line.text.includes('不考') || col0 === '不考' || restText === '不考') {
            if (activeSegment && activeSegment.hasLines) {
              activeSegment.bottomY = Math.min(activeSegment.bottomY, line.y + 8);
              pageSegments.push(activeSegment);
            }
            activeSegment = {
              muscle: null,
              topY: line.y + 10,
              bottomY: line.y - 10,
              hasLines: true,
              isExcluded: true
            };
            pageSegments.push(activeSegment);
            activeSegment = null;
            currentMuscle = null;
            continue;
          }

          const startsNewMuscle = isMuscleNameHeader(col0, cells, currentMuscle);

          if (startsNewMuscle) {
            if (activeSegment && activeSegment.hasLines && !activeSegment.isExcluded) {
              pageSegments.push(activeSegment);
            }
            if (currentMuscle && !currentMuscle.isNotTested) {
              muscles.push(currentMuscle);
            }

            const { zhName, enName } = splitChineseAndEnglishMuscleName(col0);

            currentMuscle = {
              id: `${fileName}__${muscles.length}__${enName || zhName}`,
              sourceFile: fileName,
              rawNameCell: col0,
              zhName: zhName || col0,
              enName: sanitizeEnglishMuscleName(enName),
              origin: cells.col1.trim(),
              insertion: cells.col2.trim(),
              innervation: cells.col3.trim(),
              action: cells.col4.trim(),
              palpation: cells.col5.trim(),
              images: [],
              pageRefs: [page.pageNum],
              isNotTested: false
            };

            activeSegment = {
              muscle: currentMuscle,
              topY: line.y + 14,
              bottomY: line.y - 14,
              hasLines: true,
              isExcluded: false
            };
          } else if (currentMuscle) {
            // Merge cross-page / multi-line continuation into current muscle
            if (!currentMuscle.pageRefs.includes(page.pageNum)) {
              currentMuscle.pageRefs.push(page.pageNum);
            }

            if (!activeSegment) {
              activeSegment = {
                muscle: currentMuscle,
                topY: line.y + 14,
                bottomY: line.y - 14,
                hasLines: true,
                isExcluded: false
              };
            } else {
              if (!activeSegment.hasLines) {
                activeSegment.topY = line.y + 14;
                activeSegment.hasLines = true;
              }
              activeSegment.bottomY = Math.min(activeSegment.bottomY, line.y - 14);
            }

            if (col0 && !isDiagramCaption(col0)) {
              currentMuscle.rawNameCell = joinTextSmoothly(currentMuscle.rawNameCell, col0);
              const updatedNames = splitChineseAndEnglishMuscleName(currentMuscle.rawNameCell);
              if (updatedNames.zhName) currentMuscle.zhName = updatedNames.zhName;
              const cleanedEn = sanitizeEnglishMuscleName(updatedNames.enName);
              if (cleanedEn) currentMuscle.enName = cleanedEn;
            }
            if (cells.col1) currentMuscle.origin = joinTextSmoothly(currentMuscle.origin, cells.col1);
            if (cells.col2) currentMuscle.insertion = joinTextSmoothly(currentMuscle.insertion, cells.col2);
            if (cells.col3) currentMuscle.innervation = joinTextSmoothly(currentMuscle.innervation, cells.col3);
            if (cells.col4) currentMuscle.action = joinTextSmoothly(currentMuscle.action, cells.col4);
            if (cells.col5) currentMuscle.palpation = joinTextSmoothly(currentMuscle.palpation, cells.col5);
          }
        }

        if (activeSegment && activeSegment.hasLines && !activeSegment.isExcluded) {
          pageSegments.push(activeSegment);
        }

        // Assign ALL images across the entire horizontal row (anatomical diagram + all palpation photos) to matching muscle segments
        assignHorizontalRowImagesToSegments(page.images, pageSegments, page.height);
      }

      if (currentMuscle && !currentMuscle.isNotTested) {
        muscles.push(currentMuscle);
      }

      for (const m of muscles) {
        const finalSplit = splitChineseAndEnglishMuscleName(m.rawNameCell);
        if (finalSplit.zhName) m.zhName = finalSplit.zhName;
        m.enName = sanitizeEnglishMuscleName(finalSplit.enName || m.enName);
      }

      if (muscles.length === 0 && pagesData.length > 0) {
        const combinedText = pagesData
          .map((p) => groupItemsIntoLines(p.items).map((l) => l.text).join('\n'))
          .join('\n\n')
          .trim();
        if (combinedText) {
          const baseName = fileName.replace(/\.pdf$/i, '');
          muscles.push({
            id: `${fileName}__0__Document`,
            sourceFile: fileName,
            rawNameCell: baseName,
            zhName: baseName,
            enName: sanitizeEnglishMuscleName(baseName) || 'Muscle Reference',
            origin: '（請參閱原文內容）',
            insertion: '（請參閱原文內容）',
            innervation: '（請參閱原文內容）',
            action: '（請參閱原文內容）',
            palpation: combinedText,
            images: pagesData.flatMap((p) => p.images),
            pageRefs: [1],
            isNotTested: false
          });
        }
      }

      return muscles;
    }

    // Match every image on the page to its horizontal muscle row band (covering col 0 anatomy diagram + col 5 palpation photos)
    function assignHorizontalRowImagesToSegments(pageImages, pageSegments, pageHeight) {
      if (!pageImages || pageImages.length === 0 || !pageSegments || pageSegments.length === 0) {
        return;
      }

      // Compute clean non-overlapping vertical bands for each row on the page
      const bands = pageSegments.map((seg, idx) => {
        const prevSeg = idx > 0 ? pageSegments[idx - 1] : null;
        const nextSeg = idx < pageSegments.length - 1 ? pageSegments[idx + 1] : null;

        const upperBound = prevSeg
          ? (prevSeg.bottomY + seg.topY) / 2
          : Math.max(seg.topY + 24, pageHeight);
        const lowerBound = nextSeg
          ? (seg.bottomY + nextSeg.topY) / 2
          : Math.min(seg.bottomY - 40, 0);

        return {
          seg,
          upperBound,
          lowerBound
        };
      });

      for (const band of bands) {
        if (!band.seg.muscle || band.seg.isExcluded) continue;

        // Collect all images whose vertical span overlaps or sits within this muscle row's horizontal band
        const rowImages = pageImages.filter((img) => {
          const imgCenterY = img.y;
          const withinCenter = imgCenterY <= band.upperBound && imgCenterY >= band.lowerBound;
          const overlapTop = Math.min(img.maxY, band.upperBound);
          const overlapBottom = Math.max(img.minY, band.lowerBound);
          const overlapHeight = Math.max(0, overlapTop - overlapBottom);
          const significantOverlap = img.height > 0 && overlapHeight / img.height >= 0.45;
          return withinCenter || significantOverlap;
        });

        // Sort images within the same horizontal row from left to right (e.g., Col 0 anatomy diagram first, Col 5 palpation photos next)
        rowImages.sort((a, b) => {
          if (Math.abs(a.x - b.x) > 12) return a.x - b.x;
          return b.y - a.y;
        });

        for (const img of rowImages) {
          const alreadyAdded = band.seg.muscle.images.some(
            (existing) =>
              existing.src === img.src &&
              Math.abs((existing.x ?? 0) - img.x) < 8 &&
              Math.abs((existing.y ?? 0) - img.y) < 8
          );
          if (!alreadyAdded) {
            band.seg.muscle.images.push(img);
          }
        }
      }
    }

    function detectColumnBoundaries(pagesData) {
      let maxW = 800;
      for (const p of pagesData) {
        if (p.width > maxW) maxW = p.width;
      }

      for (const p of pagesData) {
        const lines = groupItemsIntoLines(p.items);
        for (const line of lines) {
          const lower = line.text.toLowerCase();
          if (
            (lower.includes('origin') || lower.includes('起點')) &&
            (lower.includes('palpation') || lower.includes('觸診') || lower.includes('action'))
          ) {
            const originItem = line.items.find((it) => /origin|起點/i.test(it.str));
            const insItem = line.items.find((it) => /insertion|止點/i.test(it.str));
            const nerveItem = line.items.find((it) => /神經|innervation|nerve/i.test(it.str));
            const actionItem = line.items.find((it) => /action|動作/i.test(it.str));
            const palpItem = line.items.find((it) => /palpation|觸診/i.test(it.str));

            const c1 = originItem ? originItem.x - 12 : maxW * 0.16;
            const c2 = insItem ? insItem.x - 12 : maxW * 0.34;
            const c3 = nerveItem ? nerveItem.x - 12 : maxW * 0.52;
            const c4 = actionItem ? actionItem.x - 12 : maxW * 0.65;
            const c5 = palpItem ? palpItem.x - 12 : maxW * 0.77;

            if (c1 < c2 && c2 < c3 && c3 < c4) {
              return { c1, c2, c3, c4, c5 };
            }
          }
        }
      }

      return {
        c1: maxW * 0.16,
        c2: maxW * 0.34,
        c3: maxW * 0.52,
        c4: maxW * 0.65,
        c5: maxW * 0.77
      };
    }

    function groupItemsIntoLines(items) {
      const sorted = [...items].sort((a, b) => {
        if (Math.abs(b.y - a.y) > 4.5) return b.y - a.y;
        return a.x - b.x;
      });

      const lines = [];
      for (const item of sorted) {
        let matchedLine = null;
        for (const line of lines) {
          if (Math.abs(line.y - item.y) <= 5.5) {
            matchedLine = line;
            break;
          }
        }
        if (matchedLine) {
          matchedLine.items.push(item);
        } else {
          lines.push({ y: item.y, items: [item] });
        }
      }

      for (const line of lines) {
        line.items.sort((a, b) => a.x - b.x);
        line.text = line.items
          .map((it) => it.str.trim())
          .filter(Boolean)
          .join(' ')
          .trim();
      }

      return lines.filter((l) => l.text.length > 0);
    }

    function splitLineIntoColumns(items, bounds) {
      const cols = { col0: [], col1: [], col2: [], col3: [], col4: [], col5: [] };
      for (const it of items) {
        const s = it.str.trim();
        if (!s) continue;
        if (it.x < bounds.c1) cols.col0.push(s);
        else if (it.x < bounds.c2) cols.col1.push(s);
        else if (it.x < bounds.c3) cols.col2.push(s);
        else if (it.x < bounds.c4) cols.col3.push(s);
        else if (it.x < bounds.c5) cols.col4.push(s);
        else cols.col5.push(s);
      }
      return {
        col0: cols.col0.join(' '),
        col1: cols.col1.join(' '),
        col2: cols.col2.join(' '),
        col3: cols.col3.join(' '),
        col4: cols.col4.join(' '),
        col5: cols.col5.join(' ')
      };
    }

    function isTableHeaderLine(text) {
      const t = text.toLowerCase();
      const hits = [
        t.includes('origin'),
        t.includes('insertion'),
        t.includes('action'),
        t.includes('palpation'),
        t.includes('起點'),
        t.includes('止點'),
        t.includes('觸診')
      ].filter(Boolean).length;
      return hits >= 2;
    }

    function isDiagramCaption(text) {
      return /^[\u4e00-\u9fa5]{2,5}$/.test(text.trim());
    }

    function isMuscleNameHeader(col0, cells, currentMuscle) {
      if (!col0) return false;
      const trimmed = col0.trim();
      if (!trimmed) return false;

      const hasCjk = /[\u4e00-\u9fff\u3400-\u4dbf]/.test(trimmed);
      if (!hasCjk && currentMuscle) {
        return false;
      }

      const hasChineseMuscleSuffix = /(肌|闊筋膜張肌|髂腰肌|梨狀肌|縫匠肌|股薄肌|恥骨肌|閉孔外肌|閉孔內肌|股方肌)$/.test(
        trimmed
      );
      const hasEnglishMuscleName = /[A-Z][a-z]{2,}/.test(trimmed);
      const hasBodyContent = Boolean(cells.col1 || cells.col2 || cells.col5);

      if ((hasChineseMuscleSuffix || (hasCjk && hasEnglishMuscleName)) && trimmed.length >= 2) {
        return hasBodyContent || hasChineseMuscleSuffix;
      }
      return false;
    }

    function sanitizeEnglishMuscleName(rawEn) {
      if (!rawEn) return '';
      return dehyphenateBrokenEnglishWords(String(rawEn))
        .replace(/[\u4e00-\u9fff\u3400-\u4dbf\u3000-\u303f\uff00-\uffef]/g, ' ')
        .replace(/[0-9]+/g, ' ')
        .replace(/^[^A-Za-z]+|[^A-Za-z\)]+$/g, '')
        .replace(/\s+/g, ' ')
        .trim();
    }

    function dehyphenateBrokenEnglishWords(text) {
      if (!text) return '';
      // Join English word fragments broken across lines by soft hyphens (e.g., "Brachiora- dialis" or "Brachiora-dialis" -> "Brachioradialis")
      // Preserves numeric/spinal root ranges like L2-L4, C5-C6, S1-S2 because digits precede/follow the hyphen
      return String(text).replace(/([A-Za-z]{2,})[-‐‑‒–]\s*([a-z]{2,})/g, '$1$2');
    }

    function splitChineseAndEnglishMuscleName(raw) {
      const cleaned = dehyphenateBrokenEnglishWords(raw.trim());
      const match = cleaned.match(/^([\u4e00-\u9fa5·\s]+?)\s*([A-Za-z][A-Za-z\s\-\(\)]*)$/);
      if (match) {
        return {
          zhName: match[1].trim(),
          enName: sanitizeEnglishMuscleName(match[2])
        };
      }
      const onlyEnMatches = cleaned.match(/[A-Za-z][A-Za-z\s\-\(\)]*/g);
      const onlyZhMatches = cleaned.match(/[\u4e00-\u9fa5]+(?:\s*[\u4e00-\u9fa5]+)*/g);
      return {
        zhName: onlyZhMatches ? onlyZhMatches.join(' ').trim() : cleaned,
        enName: onlyEnMatches ? sanitizeEnglishMuscleName(onlyEnMatches.join(' ')) : ''
      };
    }

    function joinTextSmoothly(prev, next) {
      if (!prev) return dehyphenateBrokenEnglishWords(next.trim());
      if (!next) return dehyphenateBrokenEnglishWords(prev.trim());
      const a = prev.trim();
      const b = next.trim();
      if (/([A-Za-z]{2,})[-‐‑‒–]$/.test(a) && /^[a-z]{2,}/.test(b)) {
        return dehyphenateBrokenEnglishWords(a.replace(/[-‐‑‒–]$/, '') + b);
      }
      const aIsCjk = /[\u4e00-\u9fa5]$/.test(a);
      const bIsCjk = /^[\u4e00-\u9fa5]/.test(b);
      if (aIsCjk && bIsCjk) return a + b;
      return dehyphenateBrokenEnglishWords(`${a} ${b}`);
    }

    function splitChineseAndEnglishMuscleName(raw) {
      const cleaned = raw.trim();
      const match = cleaned.match(/^([\u4e00-\u9fa5·\s]+?)\s*([A-Za-z][A-Za-z\s\-\(\)]*)$/);
      if (match) {
        return {
          zhName: match[1].trim(),
          enName: sanitizeEnglishMuscleName(match[2])
        };
      }
      const onlyEnMatches = cleaned.match(/[A-Za-z][A-Za-z\s\-\(\)]*/g);
      const onlyZhMatches = cleaned.match(/[\u4e00-\u9fa5]+(?:\s*[\u4e00-\u9fa5]+)*/g);
      return {
        zhName: onlyZhMatches ? onlyZhMatches.join(' ').trim() : cleaned,
        enName: onlyEnMatches ? sanitizeEnglishMuscleName(onlyEnMatches.join(' ')) : ''
      };
    }

    function joinTextSmoothly(prev, next) {
      if (!prev) return next.trim();
      if (!next) return prev.trim();
      const a = prev.trim();
      const b = next.trim();
      if (a.endsWith('-')) return a + b;
      const aIsCjk = /[\u4e00-\u9fa5]$/.test(a);
      const bIsCjk = /^[\u4e00-\u9fa5]/.test(b);
      if (aIsCjk && bIsCjk) return a + b;
      return `${a} ${b}`;
    }

    // ==================== COVER UI & SINGLE-TEACHER CHECKBOX ====================
    function assignFileTeacher(fileId, teacher) {
      const file = state.uploadedFiles.find((f) => f.id === fileId);
      if (!file) return;
      file.teacher = teacher;
      file.checked = false;
      recomputeActiveTeacher();
      renderCoverUI();
      showToast(`已將「${file.fileName}」歸入${teacher === 'yaling' ? '雅凌' : '詩辰'}`, 'info');
    }

    function toggleFileCheckbox(fileId, isChecked) {
      const targetFile = state.uploadedFiles.find((f) => f.id === fileId);
      if (!targetFile) return;

      if (isChecked) {
        state.uploadedFiles.forEach((f) => {
          if (f.teacher !== targetFile.teacher) {
            f.checked = false;
          }
        });
        targetFile.checked = true;
        state.activeTeacher = targetFile.teacher;
      } else {
        targetFile.checked = false;
        recomputeActiveTeacher();
      }
      renderCoverUI();
    }

    function recomputeActiveTeacher() {
      const checkedFiles = state.uploadedFiles.filter((f) => f.checked);
      state.activeTeacher = checkedFiles.length === 0 ? null : checkedFiles[0].teacher;
    }

    function getCheckedMusclesForActiveTeacher() {
      if (!state.activeTeacher) return [];
      return state.uploadedFiles
        .filter((f) => f.teacher === state.activeTeacher && f.checked)
        .flatMap((f) => f.muscles);
    }

    function renderCoverUI() {
      document.getElementById('clearAllFilesBtn').disabled = state.uploadedFiles.length === 0;

      const unassignedFiles = state.uploadedFiles.filter((f) => f.teacher === 'unassigned');
      const unassignedBox = document.getElementById('unassignedBox');
      const unassignedList = document.getElementById('unassignedList');

      if (unassignedFiles.length > 0) {
        unassignedBox.classList.remove('hidden');
        unassignedList.innerHTML = unassignedFiles
          .map(
            (f) => `
          <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-2 bg-white border border-amber-200 rounded-xl px-3.5 py-2.5">
            <span class="text-sm font-medium text-slate-800 truncate">${escapeHtml(f.fileName)}</span>
            <div class="flex items-center gap-2 shrink-0">
              <button type="button" onclick="assignFileTeacher('${f.id}', 'yaling')" class="px-3 py-1 rounded-lg text-xs font-semibold bg-teal-50 text-teal-800 hover:bg-teal-100 cursor-pointer">
                歸入雅凌
              </button>
              <button type="button" onclick="assignFileTeacher('${f.id}', 'shichen')" class="px-3 py-1 rounded-lg text-xs font-semibold bg-indigo-50 text-indigo-800 hover:bg-indigo-100 cursor-pointer">
                歸入詩辰
              </button>
            </div>
          </div>
        `
          )
          .join('');
      } else {
        unassignedBox.classList.add('hidden');
        unassignedList.innerHTML = '';
      }

      renderTeacherColumn('yaling', 'yalingFileList', 'yalingPoolBadge', 'teal');
      renderTeacherColumn('shichen', 'shichenFileList', 'shichenPoolBadge', 'indigo');

      const checkedMuscles = getCheckedMusclesForActiveTeacher();
      const checkedFiles = state.uploadedFiles.filter((f) => f.checked);
      const startBtn = document.getElementById('startExamBtn');
      const summaryText = document.getElementById('selectionSummaryText');
      const detailText = document.getElementById('selectionDetailText');

      const minRequired = state.activeTeacher === 'yaling' ? 2 : 1;

      if (!state.activeTeacher || checkedFiles.length === 0) {
        startBtn.disabled = true;
        summaryText.textContent = '尚未勾選任何測驗範圍';
        detailText.textContent = '請於左側「雅凌」或右側「詩辰」勾選檔案（同一時間僅能勾選單一老師）。';
      } else if (checkedMuscles.length < minRequired) {
        startBtn.disabled = true;
        const teacherLabel = state.activeTeacher === 'yaling' ? '雅凌' : '詩辰';
        summaryText.textContent = `${teacherLabel}題庫數量不足（目前 ${checkedMuscles.length} 題，至少需 ${minRequired} 題）`;
        detailText.textContent = '請勾選更多包含肌肉條目的 PDF 檔案。';
      } else {
        startBtn.disabled = false;
        const teacherLabel = state.activeTeacher === 'yaling' ? '雅凌' : '詩辰';
        const ruleDesc =
          state.activeTeacher === 'yaling'
            ? '每次抽 2 條肌肉（不可換肌肉）'
            : '每次抽 1 條肌肉（可換肌肉 1 次）';
        summaryText.textContent = `已選定「${teacherLabel}」・共 ${checkedMuscles.length} 條肌肉納入題庫`;
        detailText.textContent = `已勾選 ${checkedFiles.length} 個檔案｜計時 03:00｜${ruleDesc}`;
      }
    }

    function renderTeacherColumn(teacherKey, listElId, badgeElId, colorName) {
      const listEl = document.getElementById(listElId);
      const badgeEl = document.getElementById(badgeElId);
      const files = state.uploadedFiles.filter((f) => f.teacher === teacherKey);

      const selectedCount = files
        .filter((f) => f.checked)
        .reduce((acc, f) => acc + f.muscles.length, 0);

      badgeEl.textContent = `已選 ${selectedCount} 題`;

      if (files.length === 0) {
        listEl.innerHTML = `
          <div class="text-sm text-slate-400 text-center py-8 border border-dashed border-slate-100 rounded-xl">
            尚未上傳${teacherKey === 'yaling' ? '雅凌' : '詩辰'}老師的檔案
          </div>
        `;
        return;
      }

      listEl.innerHTML = files
        .map((file) => {
          const activeClass = file.checked
            ? `bg-${colorName}-50/70 border-${colorName}-300`
            : 'bg-white border-slate-200 hover:border-slate-300';

          return `
            <label class="flex items-start justify-between gap-3 p-3.5 rounded-xl border ${activeClass} transition cursor-pointer select-none">
              <div class="flex items-start gap-3 min-w-0">
                <input
                  type="checkbox"
                  ${file.checked ? 'checked' : ''}
                  onchange="toggleFileCheckbox('${file.id}', this.checked)"
                  class="mt-1 w-4 h-4 rounded border-slate-300 text-teal-700 focus:ring-teal-700 cursor-pointer"
                />
                <div class="min-w-0">
                  <div class="text-sm font-semibold text-slate-900 break-all">${escapeHtml(file.fileName)}</div>
                  <div class="text-xs text-slate-500 mt-0.5">收錄 ${file.muscles.length} 條肌肉</div>
                </div>
              </div>
            </label>
          `;
        })
        .join('');
    }

    // ==================== QUIZ LOGIC ====================
    function startExamSession() {
      const pool = getCheckedMusclesForActiveTeacher();
      const teacher = state.activeTeacher;
      const neededCount = teacher === 'yaling' ? 2 : 1;

      if (!teacher || pool.length < neededCount) {
        showToast('請先勾選足夠數量的肌肉範圍', 'warn');
        return;
      }

      const drawn = pickMusclesWithoutImmediateRepeat(pool, neededCount, state.quiz.lastDrawnIds);
      state.quiz.teacher = teacher;
      state.quiz.muscles = drawn;
      state.quiz.remainingSeconds = 180;
      state.quiz.swapUsed = false;
      state.quiz.lastDrawnIds = new Set(drawn.map((m) => m.id));

      navigateTo('quiz');
      renderQuizScreen();
      startCountdownTimer();
    }

    function drawNextFromCurrentScope() {
      const pool = getCheckedMusclesForActiveTeacher();
      const teacher = state.quiz.teacher || state.activeTeacher;
      const neededCount = teacher === 'yaling' ? 2 : 1;

      if (!teacher || pool.length < neededCount) {
        navigateTo('cover');
        return;
      }

      const drawn = pickMusclesWithoutImmediateRepeat(pool, neededCount, state.quiz.lastDrawnIds);
      state.quiz.teacher = teacher;
      state.quiz.muscles = drawn;
      state.quiz.remainingSeconds = 180;
      state.quiz.swapUsed = false;
      state.quiz.lastDrawnIds = new Set(drawn.map((m) => m.id));

      navigateTo('quiz');
      renderQuizScreen();
      startCountdownTimer();
    }

    function pickMusclesWithoutImmediateRepeat(pool, count, excludedIds) {
      const eligible = pool.filter((m) => !excludedIds.has(m.id));
      const candidates = eligible.length >= count ? [...eligible] : [...pool];

      for (let i = candidates.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        [candidates[i], candidates[j]] = [candidates[j], candidates[i]];
      }

      const selected = candidates.slice(0, count);
      if (selected.length < count) {
        for (const m of pool) {
          if (!selected.some((s) => s.id === m.id)) {
            selected.push(m);
            if (selected.length === count) break;
          }
        }
      }
      return selected;
    }

    function handleSwapMuscle() {
      if (state.quiz.teacher !== 'shichen' || state.quiz.swapUsed) return;

      const pool = getCheckedMusclesForActiveTeacher();
      const currentIds = new Set([
        ...state.quiz.lastDrawnIds,
        ...state.quiz.muscles.map((m) => m.id)
      ]);

      let candidates = pool.filter((m) => !currentIds.has(m.id));
      if (candidates.length === 0) {
        candidates = pool.filter((m) => !state.quiz.muscles.some((cur) => cur.id === m.id));
      }
      if (candidates.length === 0) {
        candidates = pool;
      }

      const nextMuscle = candidates[Math.floor(Math.random() * candidates.length)];
      state.quiz.muscles = [nextMuscle];
      state.quiz.swapUsed = true;
      state.quiz.lastDrawnIds = new Set([nextMuscle.id]);

      renderQuizScreen();
      showToast('已更換肌肉（計時器繼續倒數）', 'info');
    }

    function startCountdownTimer() {
      stopCountdownTimer();
      updateTimerUI();

      state.quiz.timerId = setInterval(() => {
        state.quiz.remainingSeconds -= 1;
        updateTimerUI();

        if (state.quiz.remainingSeconds <= 0) {
          state.quiz.remainingSeconds = 0;
          updateTimerUI();
          stopCountdownTimer();
          finishExamAndShowAnswer(true);
        }
      }, 1000);
    }

    function stopCountdownTimer() {
      if (state.quiz.timerId) {
        clearInterval(state.quiz.timerId);
        state.quiz.timerId = null;
      }
    }

    function updateTimerUI() {
      const sec = Math.max(0, state.quiz.remainingSeconds);
      const mm = String(Math.floor(sec / 60)).padStart(2, '0');
      const ss = String(sec % 60).padStart(2, '0');
      const display = document.getElementById('countdownDisplay');
      display.textContent = `${mm}:${ss}`;

      if (sec <= 20) {
        display.classList.remove('text-slate-900');
        display.classList.add('text-rose-600');
      } else {
        display.classList.remove('text-rose-600');
        display.classList.add('text-slate-900');
      }
    }

    function renderQuizScreen() {
      const teacher = state.quiz.teacher;
      const pill = document.getElementById('quizTeacherPill');
      const hint = document.getElementById('quizRuleHint');
      const container = document.getElementById('quizMusclesContainer');
      const swapBtn = document.getElementById('swapMuscleBtn');

      if (teacher === 'yaling') {
        pill.className =
          'inline-flex items-center gap-2 px-3.5 py-1 rounded-full text-xs font-bold mb-3 bg-teal-50 text-teal-800 border border-teal-200';
        pill.innerHTML = '<span>雅凌作答模式</span>';
        hint.textContent = '雅凌：上下同時顯示 2 條肌肉（僅英文名稱・不可換肌肉）';
        swapBtn.classList.add('hidden');
      } else {
        pill.className =
          'inline-flex items-center gap-2 px-3.5 py-1 rounded-full text-xs font-bold mb-3 bg-indigo-50 text-indigo-800 border border-indigo-200';
        pill.innerHTML = '<span>詩辰作答模式</span>';
        hint.textContent = '詩辰：顯示 1 條肌肉（僅英文名稱・可換肌肉 1 次，不重置計時）';
        swapBtn.classList.remove('hidden');
        swapBtn.disabled = state.quiz.swapUsed;
        swapBtn.textContent = state.quiz.swapUsed ? '已使用換肌肉（0 / 1）' : '換肌肉（剩餘 1 次）';
      }

      container.innerHTML = state.quiz.muscles
        .map((m, idx) => {
          const englishOnly = getStrictEnglishName(m);
          return `
            <div class="rounded-2xl border border-slate-200 bg-slate-50/70 px-6 py-8 sm:py-10 text-center">
              ${
                teacher === 'yaling'
                  ? `<div class="text-xs font-bold uppercase tracking-wider text-teal-700 mb-2">肌肉 ${idx + 1} / 2</div>`
                  : ''
              }
              <div class="font-display text-3xl sm:text-4xl md:text-5xl font-extrabold text-slate-900 tracking-tight leading-snug break-words">
                ${escapeHtml(englishOnly)}
              </div>
            </div>
          `;
        })
        .join('');
    }

    function getStrictEnglishName(muscle) {
      const sanitizedPrimary = sanitizeEnglishMuscleName(muscle.enName || '');
      if (sanitizedPrimary) return sanitizedPrimary;

      const sanitizedRaw = sanitizeEnglishMuscleName(muscle.rawNameCell || '');
      if (sanitizedRaw) return sanitizedRaw;

      return 'English Muscle Name';
    }

    function finishExamAndShowAnswer(autoByTimeout = false) {
      stopCountdownTimer();

      const statusBadge = document.getElementById('answerStatusBadge');
      if (autoByTimeout) {
        statusBadge.textContent = '倒數時間到・自動顯示原文解答';
        statusBadge.className =
          'px-2.5 py-1 rounded-lg text-xs font-bold bg-amber-50 text-amber-800 border border-amber-200';
      } else {
        statusBadge.textContent = '結束作答・原文解答';
        statusBadge.className =
          'px-2.5 py-1 rounded-lg text-xs font-bold bg-emerald-50 text-emerald-700 border border-emerald-200';
      }

      const teacherLabel = state.quiz.teacher === 'yaling' ? '雅凌老師範圍' : '詩辰老師範圍';
      document.getElementById('answerTeacherText').textContent = `作答範圍：${teacherLabel}`;

      renderAnswerAndSupplements(state.quiz.muscles);
      navigateTo('answer');
    }

    // ==================== ANSWER & SUPPLEMENT ====================
    function renderAnswerAndSupplements(drawnMuscles) {
      const primaryListEl = document.getElementById('primaryAnswersList');
      const supplementSection = document.getElementById('supplementSection');
      const supplementCardsEl = document.getElementById('supplementCardsList');

      primaryListEl.innerHTML = drawnMuscles
        .map((m, idx) =>
          renderMuscleDetailCard(m, {
            badgeLabel: drawnMuscles.length > 1 ? `作答題目 ${idx + 1}` : '作答題目',
            accentClass:
              state.quiz.teacher === 'yaling'
                ? 'text-teal-800 bg-teal-50 border-teal-200'
                : 'text-indigo-800 bg-indigo-50 border-indigo-200'
          })
        )
        .join('');

      const supplements = findReferencedMusclesForPalpation(drawnMuscles);

      if (supplements.length > 0) {
        supplementSection.classList.remove('hidden');
        supplementCardsEl.innerHTML = supplements
          .map((item) =>
            renderMuscleDetailCard(item.muscle, {
              badgeLabel: `關聯補充（提及於「${item.triggeredByMuscleName}」）`,
              accentClass: 'text-amber-800 bg-amber-50 border-amber-200'
            })
          )
          .join('');
      } else {
        supplementSection.classList.add('hidden');
        supplementCardsEl.innerHTML = '';
      }
    }

    function findReferencedMusclesForPalpation(drawnMuscles) {
      const results = [];
      const seenMuscleIds = new Set(drawnMuscles.map((m) => m.id));

      const allRecords = [];
      for (const f of state.uploadedFiles) {
        for (const m of f.muscles) {
          allRecords.push({ file: f, muscle: m });
        }
      }

      for (const dm of drawnMuscles) {
        const palpText = dm.palpation || '';
        if (!palpText.trim()) continue;

        const similarityPatterns = [
          /(?:與|和|跟|同|如|比照)\s*([\u4e00-\u9fa5]{2,8}(?:肌|闊筋膜張肌|髂腰肌|梨狀肌|縫匠肌|股薄肌|恥骨肌|閉孔外肌|閉孔內肌|股方肌))\s*(?:相同|一樣|類似|一致|方式|手法|觸診|動作)?/g,
          /([\u4e00-\u9fa5]{2,8}(?:肌|闊筋膜張肌|髂腰肌|梨狀肌|縫匠肌|股薄肌|恥骨肌|閉孔外肌|閉孔內肌|股方肌))\s*(?:相同|一樣|類似|一致)/g,
          /(?:同|與|跟)\s*([A-Z][a-z]+(?:\s+[a-z]+){0,2})/g
        ];

        const candidateNames = new Set();
        for (const pat of similarityPatterns) {
          let match;
          while ((match = pat.exec(palpText)) !== null) {
            const rawTarget = (match[1] || '').trim();
            if (rawTarget && rawTarget !== dm.zhName && !dm.rawNameCell.includes(rawTarget)) {
              candidateNames.add(rawTarget);
            }
          }
        }

        if (/相同|一樣|同|類似|一致/.test(palpText)) {
          for (const rec of allRecords) {
            if (rec.muscle.id === dm.id) continue;
            if (rec.muscle.zhName && rec.muscle.zhName.length >= 2 && palpText.includes(rec.muscle.zhName)) {
              candidateNames.add(rec.muscle.zhName);
            }
          }
        }

        for (const targetName of candidateNames) {
          let found = allRecords.find(
            (rec) =>
              rec.muscle.sourceFile === dm.sourceFile &&
              rec.muscle.id !== dm.id &&
              (rec.muscle.zhName.includes(targetName) ||
                targetName.includes(rec.muscle.zhName) ||
                rec.muscle.rawNameCell.includes(targetName))
          );

          if (!found) {
            found = allRecords.find(
              (rec) =>
                rec.muscle.id !== dm.id &&
                (rec.muscle.zhName.includes(targetName) ||
                  targetName.includes(rec.muscle.zhName) ||
                  rec.muscle.rawNameCell.includes(targetName))
            );
          }

          if (found && !seenMuscleIds.has(found.muscle.id)) {
            seenMuscleIds.add(found.muscle.id);
            results.push({
              muscle: found.muscle,
              triggeredByMuscleName: `${dm.zhName} ${dm.enName}`.trim()
            });
          }
        }
      }

      return results;
    }

    function renderMuscleDetailCard(muscle, options = {}) {
      const badgeLabel = options.badgeLabel || '肌肉原文';
      const accentClass = options.accentClass || 'text-slate-700 bg-slate-100 border-slate-200';

      const imagesHtml =
        muscle.images && muscle.images.length > 0
          ? `
          <div class="mt-4 pt-4 border-t border-slate-100">
            <div class="text-xs font-semibold text-slate-500 mb-2.5">該橫排全部圖片（共 ${muscle.images.length} 張・點擊可放大檢視）</div>
            <div class="grid grid-cols-2 sm:grid-cols-3 gap-3">
              ${muscle.images
                .map(
                  (img, idx) => `
                <div class="rounded-xl border border-slate-200 bg-slate-50 p-2 overflow-hidden flex flex-col items-center justify-center">
                  <img
                    src="${img.src}"
                    alt="${escapeHtml(muscle.zhName)} 圖片 ${idx + 1}"
                    onclick="openImageLightbox('${img.src}', '${escapeHtml(muscle.zhName)} ${escapeHtml(muscle.enName)}（圖 ${idx + 1}）')"
                    class="w-full h-44 object-contain rounded-lg cursor-zoom-in bg-white"
                  />
                </div>
              `
                )
                .join('')}
            </div>
          </div>
        `
          : '';

      const fields = [
        { label: '起點 (Origin)', value: dehyphenateBrokenEnglishWords(muscle.origin) },
        { label: '止點 (Insertion)', value: dehyphenateBrokenEnglishWords(muscle.insertion) },
        { label: '神經支配 (Innervation)', value: dehyphenateBrokenEnglishWords(muscle.innervation) },
        { label: '動作 (Action)', value: dehyphenateBrokenEnglishWords(muscle.action) },
        { label: '觸診 (Palpation)', value: dehyphenateBrokenEnglishWords(muscle.palpation) }
      ];

      return `
        <article class="bg-white rounded-2xl border border-slate-200 shadow-xs p-5 sm:p-7">
          <div class="flex flex-wrap items-center justify-between gap-2 pb-4 border-b border-slate-100">
            <span class="px-3 py-1 rounded-full text-xs font-bold border ${accentClass}">
              ${escapeHtml(badgeLabel)}
            </span>
            <span class="text-xs text-slate-400">
              來源檔案：${escapeHtml(muscle.sourceFile)}
            </span>
          </div>

          <div class="mt-4 mb-5">
            <h4 class="text-xl sm:text-2xl font-bold text-slate-900">
              ${escapeHtml(muscle.zhName)}
              ${
                muscle.enName && muscle.enName !== muscle.zhName
                  ? `<span class="block sm:inline sm:ml-2 font-display text-lg sm:text-xl font-semibold text-slate-600">${escapeHtml(muscle.enName)}</span>`
                  : ''
              }
            </h4>
          </div>

          <dl class="divide-y divide-slate-100 text-sm">
            ${fields
              .map(
                (f) => `
              <div class="py-3 grid grid-cols-1 sm:grid-cols-12 gap-1.5 sm:gap-4">
                <dt class="sm:col-span-3 font-semibold text-slate-600">${escapeHtml(f.label)}</dt>
                <dd class="sm:col-span-9 text-slate-800 leading-relaxed whitespace-pre-line">${escapeHtml(f.value || '（原文無記載）')}</dd>
              </div>
            `
              )
              .join('')}
          </dl>

          ${imagesHtml}
        </article>
      `;
    }

    function escapeHtml(str) {
      if (!str) return '';
      return String(str)
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#039;');
    }

    renderCoverUI();
  </script>
</body>
</html>
