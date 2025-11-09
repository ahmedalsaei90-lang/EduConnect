import { useState, useEffect } from 'react';
import { useNavigate, useParams } from 'react-router-dom';

import Button from '@/components/common/Button';
import { useAppDispatch, useAppSelector } from '@/store';
import { fetchClassroomById, setLiveClassActive } from '@/store/slices/classroomSlice';

interface ChatMessage {
  id: string;
  user: string;
  message: string;
  timestamp: Date;
}

interface Participant {
  id: string;
  name: string;
  isMuted: boolean;
  isVideoOff: boolean;
  isHandRaised: boolean;
}

function LiveClassInterface() {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const dispatch = useAppDispatch();
  const { currentClassroom } = useAppSelector((state) => state.classroom);
  const { user } = useAppSelector((state) => state.auth);

  const [isMuted, setIsMuted] = useState(false);
  const [isVideoOff, setIsVideoOff] = useState(false);
  const [isHandRaised, setIsHandRaised] = useState(false);
  const [showChat, setShowChat] = useState(true);
  const [showParticipants, setShowParticipants] = useState(false);
  const [chatMessage, setChatMessage] = useState('');
  const [chatMessages, setChatMessages] = useState<ChatMessage[]>([
    {
      id: '1',
      user: 'System',
      message: 'Welcome to the live class!',
      timestamp: new Date(),
    },
  ]);

  // Mock participants data
  const [participants] = useState<Participant[]>([
    {
      id: '1',
      name: 'Teacher (You)',
      isMuted: false,
      isVideoOff: false,
      isHandRaised: false,
    },
    {
      id: '2',
      name: 'Student 1',
      isMuted: true,
      isVideoOff: false,
      isHandRaised: false,
    },
    {
      id: '3',
      name: 'Student 2',
      isMuted: true,
      isVideoOff: true,
      isHandRaised: false,
    },
  ]);

  useEffect(() => {
    if (id) {
      dispatch(fetchClassroomById(id));
      dispatch(setLiveClassActive(true));
    }

    return () => {
      dispatch(setLiveClassActive(false));
    };
  }, [dispatch, id]);

  const handleSendMessage = (e: React.FormEvent) => {
    e.preventDefault();
    if (chatMessage.trim()) {
      setChatMessages([
        ...chatMessages,
        {
          id: Date.now().toString(),
          user: user?.email || 'You',
          message: chatMessage,
          timestamp: new Date(),
        },
      ]);
      setChatMessage('');
    }
  };

  const handleLeaveClass = () => {
    dispatch(setLiveClassActive(false));
    navigate(`/classroom/${id}`);
  };

  return (
    <div className="flex h-[calc(100vh-4rem)] flex-col bg-gray-900">
      {/* Header */}
      <div className="flex items-center justify-between bg-gray-800 px-6 py-3">
        <div className="flex items-center space-x-4">
          <h1 className="text-lg font-semibold text-white">
            {currentClassroom?.name || 'Live Class'}
          </h1>
          <span className="flex items-center space-x-2 rounded-full bg-red-600 px-3 py-1 text-sm text-white">
            <span className="h-2 w-2 animate-pulse rounded-full bg-white"></span>
            <span>LIVE</span>
          </span>
        </div>

        <div className="flex items-center space-x-2">
          <Button
            variant="outline"
            size="sm"
            onClick={() => setShowParticipants(!showParticipants)}
            className="bg-gray-700 text-white hover:bg-gray-600"
          >
            <svg
              className="h-5 w-5"
              fill="none"
              viewBox="0 0 24 24"
              stroke="currentColor"
            >
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z"
              />
            </svg>
            <span className="ml-2">{participants.length}</span>
          </Button>
          <Button variant="danger" size="sm" onClick={handleLeaveClass}>
            Leave Class
          </Button>
        </div>
      </div>

      <div className="flex flex-1 overflow-hidden">
        {/* Main video area */}
        <div className="flex flex-1 flex-col">
          {/* Video grid */}
          <div className="flex-1 bg-gray-900 p-4">
            <div className="grid h-full gap-4 lg:grid-cols-2">
              {/* Main video (teacher or presenter) */}
              <div className="relative col-span-2 flex items-center justify-center rounded-lg bg-gray-800 lg:col-span-1">
                <div className="text-center">
                  <div className="mx-auto flex h-32 w-32 items-center justify-center rounded-full bg-primary-600 text-4xl font-bold text-white">
                    {user?.email?.charAt(0).toUpperCase() || 'T'}
                  </div>
                  <p className="mt-4 text-lg text-white">{user?.email || 'Teacher'}</p>
                  {isVideoOff && (
                    <p className="mt-2 text-sm text-gray-400">Camera is off</p>
                  )}
                </div>
                {isMuted && (
                  <div className="absolute bottom-4 right-4 rounded-full bg-red-600 p-2">
                    <svg
                      className="h-5 w-5 text-white"
                      fill="currentColor"
                      viewBox="0 0 20 20"
                    >
                      <path
                        fillRule="evenodd"
                        d="M13.477 14.89A6 6 0 015.11 6.524l8.367 8.368zm1.414-1.414L6.524 5.11a6 6 0 018.367 8.367zM18 10a8 8 0 11-16 0 8 8 0 0116 0z"
                        clipRule="evenodd"
                      />
                    </svg>
                  </div>
                )}
              </div>

              {/* Secondary videos */}
              <div className="grid gap-4 lg:grid-cols-2">
                {participants.slice(1, 5).map((participant) => (
                  <div
                    key={participant.id}
                    className="relative flex items-center justify-center rounded-lg bg-gray-800"
                  >
                    <div className="text-center">
                      <div className="mx-auto flex h-16 w-16 items-center justify-center rounded-full bg-gray-700 text-xl font-bold text-white">
                        {participant.name.charAt(0)}
                      </div>
                      <p className="mt-2 text-sm text-white">{participant.name}</p>
                    </div>
                    {participant.isHandRaised && (
                      <div className="absolute right-2 top-2 animate-bounce">
                        <span className="text-2xl">✋</span>
                      </div>
                    )}
                  </div>
                ))}
              </div>
            </div>
          </div>

          {/* Controls */}
          <div className="flex items-center justify-center space-x-4 bg-gray-800 px-6 py-4">
            <button
              onClick={() => setIsMuted(!isMuted)}
              className={`rounded-full p-4 transition-colors ${
                isMuted
                  ? 'bg-red-600 hover:bg-red-700'
                  : 'bg-gray-700 hover:bg-gray-600'
              }`}
            >
              <svg
                className="h-6 w-6 text-white"
                fill="currentColor"
                viewBox="0 0 20 20"
              >
                {isMuted ? (
                  <path
                    fillRule="evenodd"
                    d="M13.477 14.89A6 6 0 015.11 6.524l8.367 8.368zm1.414-1.414L6.524 5.11a6 6 0 018.367 8.367zM18 10a8 8 0 11-16 0 8 8 0 0116 0z"
                    clipRule="evenodd"
                  />
                ) : (
                  <path
                    fillRule="evenodd"
                    d="M7 4a3 3 0 016 0v4a3 3 0 11-6 0V4zm4 10.93A7.001 7.001 0 0017 8a1 1 0 10-2 0A5 5 0 015 8a1 1 0 00-2 0 7.001 7.001 0 006 6.93V17H6a1 1 0 100 2h8a1 1 0 100-2h-3v-2.07z"
                    clipRule="evenodd"
                  />
                )}
              </svg>
            </button>

            <button
              onClick={() => setIsVideoOff(!isVideoOff)}
              className={`rounded-full p-4 transition-colors ${
                isVideoOff
                  ? 'bg-red-600 hover:bg-red-700'
                  : 'bg-gray-700 hover:bg-gray-600'
              }`}
            >
              <svg
                className="h-6 w-6 text-white"
                fill="currentColor"
                viewBox="0 0 20 20"
              >
                <path d="M2 6a2 2 0 012-2h6a2 2 0 012 2v8a2 2 0 01-2 2H4a2 2 0 01-2-2V6zM14.553 7.106A1 1 0 0014 8v4a1 1 0 00.553.894l2 1A1 1 0 0018 13V7a1 1 0 00-1.447-.894l-2 1z" />
              </svg>
            </button>

            <button
              onClick={() => setIsHandRaised(!isHandRaised)}
              className={`rounded-full p-4 transition-colors ${
                isHandRaised
                  ? 'bg-yellow-600 hover:bg-yellow-700'
                  : 'bg-gray-700 hover:bg-gray-600'
              }`}
            >
              <span className="text-2xl">✋</span>
            </button>

            <button className="rounded-full bg-gray-700 p-4 hover:bg-gray-600">
              <svg
                className="h-6 w-6 text-white"
                fill="currentColor"
                viewBox="0 0 20 20"
              >
                <path d="M15 8a3 3 0 10-2.977-2.63l-4.94 2.47a3 3 0 100 4.319l4.94 2.47a3 3 0 10.895-1.789l-4.94-2.47a3.027 3.027 0 000-.74l4.94-2.47C13.456 7.68 14.19 8 15 8z" />
              </svg>
            </button>

            <button
              onClick={() => setShowChat(!showChat)}
              className="rounded-full bg-gray-700 p-4 hover:bg-gray-600"
            >
              <svg
                className="h-6 w-6 text-white"
                fill="currentColor"
                viewBox="0 0 20 20"
              >
                <path
                  fillRule="evenodd"
                  d="M18 10c0 3.866-3.582 7-8 7a8.841 8.841 0 01-4.083-.98L2 17l1.338-3.123C2.493 12.767 2 11.434 2 10c0-3.866 3.582-7 8-7s8 3.134 8 7zM7 9H5v2h2V9zm8 0h-2v2h2V9zM9 9h2v2H9V9z"
                  clipRule="evenodd"
                />
              </svg>
            </button>
          </div>
        </div>

        {/* Chat sidebar */}
        {showChat && (
          <div className="flex w-80 flex-col border-l border-gray-700 bg-gray-800">
            <div className="border-b border-gray-700 px-4 py-3">
              <h3 className="font-semibold text-white">Chat</h3>
            </div>

            <div className="flex-1 space-y-4 overflow-y-auto p-4">
              {chatMessages.map((msg) => (
                <div key={msg.id} className="space-y-1">
                  <div className="flex items-baseline space-x-2">
                    <span className="text-sm font-medium text-white">{msg.user}</span>
                    <span className="text-xs text-gray-400">
                      {msg.timestamp.toLocaleTimeString([], {
                        hour: '2-digit',
                        minute: '2-digit',
                      })}
                    </span>
                  </div>
                  <p className="text-sm text-gray-300">{msg.message}</p>
                </div>
              ))}
            </div>

            <form onSubmit={handleSendMessage} className="border-t border-gray-700 p-4">
              <div className="flex space-x-2">
                <input
                  type="text"
                  value={chatMessage}
                  onChange={(e) => setChatMessage(e.target.value)}
                  placeholder="Type a message..."
                  className="flex-1 rounded-lg border-gray-600 bg-gray-700 px-4 py-2 text-sm text-white placeholder-gray-400 focus:border-primary-500 focus:outline-none focus:ring-1 focus:ring-primary-500"
                />
                <button
                  type="submit"
                  className="rounded-lg bg-primary-600 px-4 py-2 text-sm font-medium text-white hover:bg-primary-700"
                >
                  Send
                </button>
              </div>
            </form>
          </div>
        )}

        {/* Participants sidebar */}
        {showParticipants && (
          <div className="flex w-64 flex-col border-l border-gray-700 bg-gray-800">
            <div className="border-b border-gray-700 px-4 py-3">
              <h3 className="font-semibold text-white">
                Participants ({participants.length})
              </h3>
            </div>

            <div className="flex-1 overflow-y-auto p-4">
              <div className="space-y-2">
                {participants.map((participant) => (
                  <div
                    key={participant.id}
                    className="flex items-center justify-between rounded-lg bg-gray-700 p-3"
                  >
                    <div className="flex items-center space-x-3">
                      <div className="flex h-8 w-8 items-center justify-center rounded-full bg-primary-600 text-sm font-bold text-white">
                        {participant.name.charAt(0)}
                      </div>
                      <span className="text-sm text-white">{participant.name}</span>
                    </div>
                    <div className="flex space-x-1">
                      {participant.isMuted && (
                        <svg
                          className="h-4 w-4 text-red-500"
                          fill="currentColor"
                          viewBox="0 0 20 20"
                        >
                          <path
                            fillRule="evenodd"
                            d="M13.477 14.89A6 6 0 015.11 6.524l8.367 8.368zm1.414-1.414L6.524 5.11a6 6 0 018.367 8.367zM18 10a8 8 0 11-16 0 8 8 0 0116 0z"
                            clipRule="evenodd"
                          />
                        </svg>
                      )}
                      {participant.isHandRaised && <span>✋</span>}
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}

export default LiveClassInterface;
